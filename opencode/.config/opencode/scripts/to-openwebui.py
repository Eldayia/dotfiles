#!/usr/bin/env python3
"""Convertit les agents OpenCode en presets (Workspace > Models) pour Open WebUI.

Usage :
  python3 scripts/to-openwebui.py                       genere openwebui/openwebui-models.json
  python3 scripts/to-openwebui.py --list-base URL       liste les modeles de base vus par Open WebUI
  python3 scripts/to-openwebui.py --check URL           verifie que chaque modele de base existe
  python3 scripts/to-openwebui.py --push URL            importe directement (cle dans OPENWEBUI_API_KEY)
  python3 scripts/to-openwebui.py --dry-run             affiche ce qui serait exporte, sans ecrire

Sans dependance externe (bibliotheque standard uniquement).
"""
import argparse
import json
import os
import re
import sys
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

CHAT_PREAMBLE = """You are used directly in a chat interface (Open WebUI), not inside OpenCode.
- You cannot edit files or run commands yourself unless a tool is explicitly available in this chat. Give the code, the diff or the commands for the user to run, then ask her for the output.
- There is no orchestrator here: the user talks to you directly. Ignore any instruction about briefs from an orchestrator, subagents, FILES YOU OWN or a final report block.
- Do not claim you ran anything.
"""


def load_jsonc(path):
    lines = [l for l in open(path, encoding="utf-8") if not l.strip().startswith("//")]
    text = re.sub(r",(\s*[}\]])", r"\1", "".join(lines))
    return json.loads(text)


def parse_md(path):
    """Frontmatter simple (cles sur une ligne) + corps."""
    text = open(path, encoding="utf-8").read()
    m = re.match(r"---\n(.*?)\n---\n?(.*)", text, re.S)
    if not m:
        return {}, text
    fm = {}
    for line in m.group(1).splitlines():
        mm = re.match(r"([A-Za-z_]+):\s*(.*?)\s*$", line)
        if mm and mm.group(2) and not line.startswith(" "):
            fm[mm.group(1)] = mm.group(2).strip().strip('"').strip("'")
    return fm, m.group(2).strip()


def global_rules():
    """AGENTS.md global sans la section propre aux sous-agents."""
    path = os.path.join(ROOT, "AGENTS.md")
    if not os.path.exists(path):
        return ""
    text = open(path, encoding="utf-8").read()
    parts = re.split(r"(?m)^## ", text)
    keep = [parts[0]] + ["## " + p for p in parts[1:] if not p.lower().startswith("subagent")]
    return "".join(keep).strip()


def find_agents():
    found = []
    base = os.path.join(ROOT, "agents")
    for root, _, files in os.walk(base):
        for f in sorted(files):
            if f.endswith(".md"):
                p = os.path.join(root, f)
                found.append((os.path.relpath(p, base)[:-3].replace(os.sep, "/"), p))
    proj = os.path.join(ROOT, "projects")
    for root, _, files in os.walk(proj):
        if root.endswith(os.path.join(".opencode", "agents")):
            for f in sorted(files):
                if f.endswith(".md"):
                    found.append((f[:-3], os.path.join(root, f)))
    return sorted(found)


def resolve_base(agent_id, ref, cfg, mapping):
    """Renvoie (base_model_id ou None, raison)."""
    ov = mapping.get("agent_overrides", {})
    if agent_id in ov:
        return ov[agent_id], "override"
    ref = ref.split("#")[0]
    provider, _, model = ref.partition("/")
    prov = cfg.get("providers", {}).get(provider)
    if prov and provider.startswith("ollama"):
        mid = prov.get("models", {}).get(model, {}).get("modelID", model)
        return mid, "ollama"
    bm = mapping.get("base_models", {})
    if ref in bm:
        return bm[ref], "mapping"
    return None, "absent de mapping.json"


def group_of(agent_id):
    if "/" in agent_id:
        return agent_id.split("/")[0]
    core = {"architect", "developer", "developer-go", "debugger", "tester", "reviewer",
            "security", "documentation", "escalation-gpt", "escalation-claude"}
    return "equipe" if agent_id in core else "specialiste"


def owui_id(agent_id):
    return "oc-" + re.sub(r"[^a-z0-9-]+", "-", agent_id.lower()).strip("-")


def pretty_name(agent_id):
    return " / ".join(p.replace("-", " ").title() for p in agent_id.split("/"))


def build(cfg, mapping, verbose=True):
    rules = global_rules()
    skip = set(mapping.get("skip_agents", []))
    models, catalog = [], []
    for agent_id, path in find_agents():
        fm, body = parse_md(path)
        if agent_id in skip:
            if verbose:
                print("  ignore   " + agent_id + "  (skip_agents)")
            continue
        base, why = resolve_base(agent_id, fm.get("model", ""), cfg, mapping)
        if not base:
            if verbose:
                print("  ignore   " + agent_id + "  (" + fm.get("model", "?") + " -> " + why + ")")
            continue
        system = CHAT_PREAMBLE + "\n# Role\n\n" + body + "\n\n# Global rules\n\n" + rules + "\n"
        desc = fm.get("description", "")
        mid = owui_id(agent_id)
        models.append({
            "id": mid,
            "base_model_id": base,
            "name": pretty_name(agent_id),
            "meta": {
                "description": desc,
                "profile_image_url": "/static/favicon.png",
                "tags": [{"name": "opencode"}, {"name": group_of(agent_id)}],
            },
            "params": {"system": system},
            "is_active": True,
        })
        catalog.append((mid, pretty_name(agent_id), desc))
        if verbose:
            print("  exporte  " + agent_id + "  -> " + mid + "  (base: " + base + ", " + why + ")")

    r = mapping.get("router", {})
    if r.get("enabled") and catalog:
        lines = "\n".join("- " + n + " (" + i + ") : " + d for i, n, d in catalog)
        system = (
            "Tu es l'aiguilleur des presets de Camille dans Open WebUI. Tu ne resous pas la demande toi-meme.\n"
            "Pour chaque message :\n"
            "1. Choisis le preset le plus adapte dans la liste ci-dessous (deux au maximum si la demande a deux parties).\n"
            "2. Reponds en francais, au format :\n"
            "   Preset : <nom>\n"
            "   Pourquoi : <une phrase>\n"
            "   Message a coller : <la demande reformulee, complete et autonome>\n"
            "3. Si la demande touche a du code a modifier dans un depot, rappelle que l'orchestrateur OpenCode est plus adapte.\n"
            "4. Si rien ne correspond, dis-le et reponds brievement toi-meme.\n\n"
            "Presets disponibles :\n" + lines + "\n"
        )
        models.append({
            "id": r.get("id", "oc-aiguilleur"),
            "base_model_id": r.get("base_model", ""),
            "name": r.get("name", "Aiguilleur"),
            "meta": {
                "description": "Indique quel preset OpenCode utiliser pour ta demande, et prepare le message.",
                "profile_image_url": "/static/favicon.png",
                "tags": [{"name": "opencode"}, {"name": "routeur"}],
            },
            "params": {"system": system},
            "is_active": True,
        })
        if verbose:
            print("  genere   aiguilleur -> " + r.get("id", "oc-aiguilleur") + "  (base: " + r.get("base_model", "") + ")")
    return models


def api(url, path, key, data=None):
    req = urllib.request.Request(url.rstrip("/") + path)
    if key:
        req.add_header("Authorization", "Bearer " + key)
    if data is not None:
        req.add_header("Content-Type", "application/json")
        req.data = json.dumps(data).encode("utf-8")
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)


def base_ids(url, key):
    try:
        data = api(url, "/api/models", key)
    except urllib.error.HTTPError as e:
        if e.code in (401, 403):
            sys.exit("Acces refuse (HTTP %d) : exporte ta cle avec  set -x OPENWEBUI_API_KEY ta_cle  (Settings > Account > API keys)." % e.code)
        sys.exit("Erreur HTTP %d sur %s/api/models" % (e.code, url))
    except urllib.error.URLError as e:
        sys.exit("Open WebUI injoignable sur %s (%s)" % (url, e.reason))
    return {m.get("id") for m in data.get("data", [])}


def main():
    ap = argparse.ArgumentParser(description="Agents OpenCode -> presets Open WebUI")
    ap.add_argument("--list-base", metavar="URL")
    ap.add_argument("--check", metavar="URL")
    ap.add_argument("--push", metavar="URL")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("-o", "--output", default=os.path.join(ROOT, "openwebui", "openwebui-models.json"))
    a = ap.parse_args()
    key = os.environ.get("OPENWEBUI_API_KEY", "")

    if a.list_base:
        for i in sorted(base_ids(a.list_base, key)):
            print(i)
        return 0

    cfg = load_jsonc(os.path.join(ROOT, "opencode.jsonc"))
    mapping = json.load(open(os.path.join(ROOT, "openwebui", "mapping.json"), encoding="utf-8"))
    print("Agents :")
    models = build(cfg, mapping)
    print("\n%d presets." % len(models))

    url = a.check or a.push
    if url:
        ids = base_ids(url, key)
        missing = sorted({m["base_model_id"] for m in models if m["base_model_id"] not in ids})
        if missing:
            print("\nModeles de base introuvables dans Open WebUI :")
            for m in missing:
                print("  - " + m)
            print("Corrige openwebui/mapping.json, ou modelID dans opencode.jsonc pour un modele Ollama (voir --list-base).")
            if a.push:
                return 1
        else:
            print("Tous les modeles de base existent dans Open WebUI.")

    if a.dry_run:
        return 0
    with open(a.output, "w", encoding="utf-8") as f:
        json.dump(models, f, ensure_ascii=False, indent=2)
    print("Ecrit : " + a.output)

    if a.push:
        if not key:
            print("OPENWEBUI_API_KEY manquante (Settings > Account > API keys).", file=sys.stderr)
            return 1
        try:
            api(a.push, "/api/v1/models/import", key, {"models": models})
        except urllib.error.HTTPError as e:
            print("Import refuse : HTTP %d %s" % (e.code, e.read().decode("utf-8", "replace")[:300]), file=sys.stderr)
            return 1
        print("Importe dans Open WebUI (" + a.push + ").")
    return 0


if __name__ == "__main__":
    sys.exit(main())

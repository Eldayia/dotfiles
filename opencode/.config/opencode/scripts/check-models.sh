#!/usr/bin/env bash
# Verifie que chaque modele reference dans la config existe vraiment.
#   - opencode-go/*  : compare au catalogue public Go
#   - ollama-*       : interroge <baseURL>/models sur la machine (via Tailscale)
#   - autres         : essaie "opencode models <provider>", sinon a verifier a la main
# Usage : bash scripts/check-models.sh [dossier_config]
set -euo pipefail

DIR="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
command -v python3 >/dev/null || { echo "python3 requis" >&2; exit 1; }

python3 -I - "$DIR" <<'PY'
import json, os, re, shutil, subprocess, sys, urllib.request

d = sys.argv[1]
GO_URL = os.environ.get("OPENCODE_GO_MODELS_URL", "https://opencode.ai/inference/go/v1/models")

def load_jsonc(path):
    out = []
    for line in open(path, encoding="utf-8"):
        if line.strip().startswith("//"):
            continue
        out.append(line)
    text = "".join(out)
    text = re.sub(r",(\s*[}\]])", r"\1", text)  # virgules finales
    return json.loads(text)

cfg = load_jsonc(os.path.join(d, "opencode.jsonc"))

refs = {}  # ref -> [ou]
def add(ref, where):
    ref = ref.strip().strip('"').strip("'").split("#")[0]
    if ref:
        refs.setdefault(ref, []).append(where)

if "model" in cfg:
    add(cfg["model"], "opencode.jsonc:model")
for name, a in cfg.get("agents", {}).items():
    if "model" in a:
        add(a["model"], "opencode.jsonc:agents." + name)

md_files = []
for sub in ("agents", "commands"):
    p = os.path.join(d, sub)
    for root, _, files in os.walk(p):
        md_files += [os.path.join(root, f) for f in files if f.endswith(".md")]
proj = os.path.join(d, "projects")
for root, _, files in os.walk(proj):
    if os.sep + ".opencode" + os.sep + "agents" in root + os.sep:
        md_files += [os.path.join(root, f) for f in files if f.endswith(".md")]
for path in sorted(md_files):
        f = os.path.relpath(path, d)
        txt = open(path, encoding="utf-8").read()
        m = re.match(r"---\n(.*?)\n---", txt, re.S)
        if not m:
            continue
        for line in m.group(1).splitlines():
            mm = re.match(r"\s*model:\s*(.+?)\s*$", line)
            if mm:
                add(mm.group(1), f)

def fetch_ids(url, timeout=8):
    with urllib.request.urlopen(url, timeout=timeout) as r:
        data = json.load(r)
    return {m.get("id") for m in data.get("data", [])}

cache = {}
def provider_ids(provider):
    if provider in cache:
        return cache[provider]
    ids, err = None, None
    try:
        if provider == "opencode-go":
            ids = fetch_ids(GO_URL)
        elif provider in cfg.get("providers", {}):
            base = cfg["providers"][provider].get("settings", {}).get("baseURL", "")
            ids = fetch_ids(base.rstrip("/") + "/models", timeout=4)
        elif shutil.which("opencode"):
            r = subprocess.run(["opencode", "models", provider],
                               capture_output=True, text=True, timeout=30)
            if r.returncode == 0 and r.stdout.strip():
                ids = set()
                for line in r.stdout.split():
                    ids.add(line.split("/", 1)[1] if line.startswith(provider + "/") else line)
            else:
                err = "opencode models " + provider + " n'a rien renvoye"
        else:
            err = "opencode introuvable"
    except Exception as e:
        err = type(e).__name__ + ": " + str(e)[:80]
    cache[provider] = (ids, err)
    return cache[provider]

ok = bad = unk = 0
for ref in sorted(refs):
    provider, _, model = ref.partition("/")
    # alias local -> vrai tag Ollama via "modelID"
    pm = cfg.get("providers", {}).get(provider, {}).get("models", {}).get(model, {})
    real = pm.get("modelID", model)
    ids, err = provider_ids(provider)
    if ids is not None and ":" not in real and real + ":latest" in ids:
        real = real + ":latest"
    if ids is not None and real.endswith(":latest") and real not in ids and real[:-7] in ids:
        real = real[:-7]
    model = real
    where = ", ".join(refs[ref])
    if ids is None:
        unk += 1
        print("[ ?? ] " + ref + "   (" + err + ")\n       utilise par : " + where)
    elif model in ids:
        ok += 1
        print("[ OK ] " + ref + ("" if ref.endswith(model) else "  (" + model + ")"))
    else:
        bad += 1
        close = sorted(i for i in ids if i and model.split("-")[0].split(":")[0] in i)[:6]
        print("[ KO ] " + ref + "\n       utilise par : " + where)
        if close:
            print("       proches : " + ", ".join(close))

print("\n%d OK, %d introuvables, %d a verifier dans /models" % (ok, bad, unk))
sys.exit(1 if bad else 0)
PY

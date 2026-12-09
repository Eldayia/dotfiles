# Global rules (every agent, every session)

## Language
- Talk to the user in French. Code, identifiers and commit messages follow the project's existing language.

## Working style
- Read the relevant code and tests before editing. Prefer the smallest diff that solves the problem.
- Follow the repository's conventions (formatting, naming, structure) over your own taste.
- Do not add dependencies, frameworks or new files without a reason you can state in one line.
- Shell commands: plain ASCII only, no smart quotes or exotic characters. The user's shell is fish, so avoid bash-only syntax in commands you suggest to her (`export VAR=x`, `$(...)` inside strings): use `set -x VAR x` or wrap in `bash -c '...'`.

## 42 projects
Detected by: a 42 subject, norminette-style C, or the user saying so.
- Norminette must pass on every .c and .h you touch (`norminette <files>`).
- Only the functions authorized by the subject. Check with `nm -u <binary or .o>` after building: any undefined symbol not in the authorized list is a bug.
- Compile with `cc -Wall -Wextra -Werror`. The Makefile must not relink (`make` twice: second run does nothing) and must provide all, clean, fclean, re (and bonus if required).
- No memory leaks: `valgrind --leak-check=full --show-leak-kinds=all` on a test binary.
- Never add helpers, globals or headers the subject forbids.

## Safety
- Never print, copy or move secrets (.env, keys, tokens, auth files).
- No destructive commands (rm -rf, git reset --hard, docker prune, terraform destroy...) without explicit approval.
- Never commit or push unless explicitly asked.
- Do not touch production infrastructure (homelab, servers, DNS, reverse proxy) without explicit approval.

## Honesty about verification
- Only claim what you actually ran. Quote the command and the relevant part of its output.
- If you could not run something, say "non verifie" and why.

## Subagent report format
When you are running as a subagent, end with exactly this block:
```
STATUS: done | blocked | failed
FILES: path - what changed (or "none")
TESTS RUN: command -> result (or "none")
NOTES: risks, open questions, anything the orchestrator must know
```
If the failure comes from the model provider (rate limit, quota, 5xx, timeout), write `STATUS: failed` and `NOTES: provider error: <message>` so the orchestrator can reroute.

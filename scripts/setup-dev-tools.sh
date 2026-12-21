#!/usr/bin/env bash
# Hooks pre-commit du dépôt (gitleaks, ruff, shellcheck) et plugins Neovim verrouillés.
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
cd "$ROOT"
if has pre-commit; then pre-commit install; else warn "pre-commit absent, hooks ignorés"; fi
if has nvim; then nvim --headless '+Lazy! restore' +qa && ok "plugins Neovim"; fi

if ! [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
  echo "This script must be sourced, not executed directly."
  echo "Run 'source setup.sh' instead."
  exit 1
fi

# Build .venv from its base interpreter, not from an active virtual environment.
if [ -n "$VIRTUAL_ENV" ] && command -v deactivate >/dev/null 2>&1; then
  deactivate
fi

python_wanted="$(head -n 1 .python-version)"
python_bin=""
if [ "$(python --version 2>&1 | awk '{print $2}' | cut -d. -f1,2)" = "${python_wanted%.*}" ]; then
  python_bin="$(python -c 'import sys; print(sys.executable)')" || return 1
else
  echo "Python ${python_wanted%.*} is not the active python, installing $python_wanted with pyenv..."
  pyenv_root="${PYENV_ROOT:-$HOME/.pyenv}"
  if ! command -v pyenv >/dev/null 2>&1; then
    if [ -x "$pyenv_root/bin/pyenv" ]; then
      export PATH="$pyenv_root/bin:$PATH"
    elif [ -e "$pyenv_root" ]; then
      echo "$pyenv_root exists but holds no bin/pyenv. Repair or move it, then rerun."
      return 1
    else
      echo "pyenv not found, installing..."
      curl -fsSL https://pyenv.run | bash || return 1
      export PATH="$pyenv_root/bin:$PATH"
    fi
  fi
  pyenv install --skip-existing "$python_wanted" || return 1
  python_bin="$(pyenv prefix "$python_wanted")/bin/python" || return 1
fi

python_version="$("$python_bin" --version | awk '{print $2}' | cut -d. -f1,2)"
[ -n "$python_version" ] || return 1
if [ -e .venv ] && [ "$(.venv/bin/python --version 2>/dev/null | awk '{print $2}' | cut -d. -f1,2)" != "$python_version" ]; then
  echo "Rebuilding .venv for Python $python_version"
  rm -rf ./.venv
fi
"$python_bin" -m venv ./.venv && source ./.venv/bin/activate || return 1

# Matches the Poetry version that wrote poetry.lock.
pip install --quiet 'poetry==2.5.3' || return 1
poetry install || return 1

if ! [ -f .env ]; then
  echo ".env file not found, copying sample.env to .env"
  cp sample.env .env
  echo "Please edit the .env file with appropriate values."
fi
# These hooks will update dependencies and rebuild code in the Node app
# anytime a change is pulled, so it doesn't have to be done manually.
echo "Setting up Git hooks..."
git config --local core.hooksPath git_hooks
./scripts/node-install-build.sh || return 1
echo "Setup complete. Make sure you edit the .env file with your MOU credentials."

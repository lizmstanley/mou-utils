#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" >/dev/null 2>&1 || exit ; pwd -P)"
VENV_PYTHON="$SCRIPT_DIR/../.venv/bin/python"
cd "$SCRIPT_DIR"/../mou_data_node || exit 1

# With .venv set up, install and build on the Node 24 bundled by nodejs-wheel-binaries.
# Its node goes first on PATH so install scripts and tsc run on it too.
# Its bin/npm cannot run from PATH, so npm runs through Python.
if [ -x "$VENV_PYTHON" ]; then
  NODE_BIN="$("$VENV_PYTHON" -c 'import os, nodejs_wheel; print(os.path.join(os.path.dirname(nodejs_wheel.__file__), "bin"))')" || exit 1
  PATH="$NODE_BIN:$PATH"
  export PATH
  run_npm() {
    "$VENV_PYTHON" -c 'import sys; from nodejs_wheel import npm; sys.exit(npm(sys.argv[1:]))' "$@"
  }
else
  run_npm() {
    npm "$@"
  }
fi

echo "Installing Node.js dependencies and building project mou_data_node on Node $(node --version)..."
run_npm install || exit 1
run_npm run build

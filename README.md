This Python project contains some utilities to help with [Minnesota Ornithologists' Union](https://moumn.org/) (MOU) data retrieval.
The website is rather dated and has no API, and we can take advantage of its unsophisticated security to pull data using web automation.
Because the data is pulled using [Puppeteer](https://pptr.dev/), it wraps a Node.js application.
Node.js 24 is bundled in the virtual environment as a dependency, and setup installs and builds the Node.js portion with it.
Running a script through the Python wrapper still needs Node.js 24 on your `PATH`; see the [Node.js README](mou_data_node/README.md) for installing it with nvm.

To run:

1. Execute `source ./setup.sh` to set up the virtual environment and install dependencies.
   1. The script must be sourced as shown!
   2. If the active `python` is not the major.minor version in `.python-version` (3.14), it installs the version in `.python-version` with [pyenv](https://github.com/pyenv/pyenv). It uses an existing pyenv in `$PYENV_ROOT` (default `~/.pyenv`) and installs pyenv only when there is none.
   3. It creates `.venv` from that Python, rebuilding a `.venv` made from another major.minor version or with a broken interpreter link, and installs the dependencies in `poetry.lock` with Poetry 2.5.3.
   4. It copies `sample.env` to `.env` if `.env` is missing.
   5. It sets up Git hooks (`git_hooks/`) that reinstall dependencies and rebuild the Node.js portion when code is pulled or checked out, then runs that install and build once.
2. Edit the `.env` file with your MOU login credentials.
3. Then you can run a script using `python mou_data_python/<script_name> [args]`.
   1. For example, to run the RQD data retrieval script: `python mou_data_python/rqd_data.py -h` to see the available options.

See the `mou_data_node` directory for more details on the Node.js portion of the project. 
You can run the Node.js scripts directly if you prefer - the [README](mou_data_node/README.md) in that directory has more information.

For those who are more interested in the technical approach, this project illustrates:

1. Using Puppeteer to log into a website and retrieve data.
2. Wrapping a Node.js application to be used in a Python project.
3. Leveraging Node.js transform streams and async generators to handle a potentially large amount of data while avoiding performance and memory issues.
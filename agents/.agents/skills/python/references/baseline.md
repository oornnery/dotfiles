# A new project's baseline

uv, ruff, ty, bandit, pytest, rumdl for Markdown, and taskipy as the task runner. Set the name, then
`uv sync` and `uv run task check`.

```toml
[project]
name = "myapp"
version = "0.1.0"
description = ""
readme = "README.md"
requires-python = ">=3.12"
dependencies = []

[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

[tool.hatch.build.targets.wheel]
packages = ["src/myapp"]

[dependency-groups]
dev = [
    "bandit>=1.8",
    "pytest>=8.0",
    "pytest-cov>=6.0",
    "ruff>=0.11",
    "rumdl>=0.4",
    "taskipy>=1.14",
    "ty>=0.0.26",
]

[tool.ruff]
line-length = 100
src = ["src", "tests"]

[tool.ruff.lint]
select = [
    "E", "W", "F",  # pycodestyle, pyflakes
    "I",            # import order
    "UP",           # modern syntax
    "B", "SIM",     # likely bugs, needless branches
    "RUF", "C4",    # ruff's own, comprehensions
    "N",            # naming
    "PT",           # pytest style
    "TC", "TID",    # typing-only imports, tidy imports
    "PTH",          # pathlib over os.path
    "PERF",         # small performance wins
    "LOG", "G",     # logging
    "S",            # security, with bandit
    "C90",          # complexity (mccabe)
]

[tool.ruff.lint.mccabe]
max-complexity = 10

[tool.ruff.lint.per-file-ignores]
"tests/**/*.py" = ["S101"]    # assert is what a test is for
"**/__init__.py" = ["F401"]   # re-exports

[tool.ruff.format]
quote-style = "single"
docstring-code-format = true

[tool.ty.rules]
all = "error"

[tool.pytest.ini_options]
testpaths = ["tests"]
addopts = ["--strict-markers", "--tb=short"]

[tool.coverage.run]
source = ["src"]
branch = true

[tool.rumdl]
disable = ["MD013", "MD033"]   # line length, inline HTML

[tool.rumdl.MD060]
enabled = true
style = "aligned"              # table columns padded to line up

[tool.taskipy.tasks]
fmt = "ruff format . && ruff check . --fix && rumdl fmt ."
lint = "ruff format --check . && ruff check . && rumdl check ."
type = "ty check"
sec = "bandit -q -r src"
test = "pytest"
check = "task lint && task type && task sec && task test"
```

`task fmt` rewrites; `task check` only reports, in the order lint, types,
security, tests. A check that fails is fixed in the code, never loosened.

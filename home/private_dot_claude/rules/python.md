---
paths:
  - "**/*.py"
  - "**/pyproject.toml"
---

Follow the project's existing tools and style. In a project that has chosen none, use uv for
dependencies, Ruff for linting and formatting, and Pyrefly for type checking.

Reference a module in the same first-party package relatively, with the fewest dots that reach it
(`from .plan import …`). Use absolute imports across package boundaries.

The formatter owns layout. Force a collection literal to stay expanded, with a comment inside it,
only when the collapsed form is harder to read.

Fix a type error with a better type, a restructuring or a runtime guard. Suppress a type error only
with a coded ignore, and only at an untyped dependency boundary, at a framework pattern the checker
cannot model, or in a test that passes invalid input on purpose. Do not pass a `dict[str, Any]` as
keyword arguments to a typed constructor.

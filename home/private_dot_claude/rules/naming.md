Follow the naming convention already used by the project, the language or the tool that reads the
name. The preferences below apply only where none exists.

Prefer kebab-case for any name the language does not dictate, above all files and directories.

Use snake_case for the keys of a map or dictionary, in code and in data files such as YAML or JSON.

A function name describes its contract at the call site. Name a pure value producer for the value
it returns, and add a verb only for a real operation or failure mode. Predicates start with `is_`,
`has_`, `can_` or `should_`. Avoid prefixes that say nothing, such as `get_`, `compute_`,
`process_` and `handle_`.

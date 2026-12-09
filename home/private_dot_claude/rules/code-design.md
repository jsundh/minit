Structure code following Ousterhout's *A Philosophy of Software Design*: reduce complexity
(anything that makes code harder to understand or change) before reducing line count.

- A function, class or module earns its existence by hiding complexity behind an interface simpler
  than its implementation. Do not add shallow wrappers or pass-through methods.
- An implementation decision belongs to one module. When changing it means touching its callers,
  the interface is wrong.
- When a design decision is not obvious, sketch a second alternative before committing to one.

Use an early `return`, `continue` or exit when it unindents a substantial block. Keep a simple
conditional as it is when a guard would only add ceremony.

Put entry points and primary functions before their helpers where the language allows it.

Separate setup, transformation, validation and side effects with blank lines, and a final return
from the work that produces it.

Keep a list sorted unless its order carries meaning.

Prefer a declarative file over a script, and a helper command over a manual sequence that will be
repeated. Make a script idempotent and have it stop at the first error.

Pin a dependency that a build or deployment consumes to an exact version, tag or checksum, never
to a moving branch.

Add a test where a defect is plausible. Assert a property every valid version must keep; exact
titles, prose or values break on every intentional edit. Leave the behavior of external tools
untested, and remove a test that another test covers.

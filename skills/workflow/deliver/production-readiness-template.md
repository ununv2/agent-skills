# Production readiness checklist

The Definition of Done for any change that serves real users or data. `deliver-architect` designs against it, `deliver-implementer` self-checks against it, and `deliver-reviewer` audits against it.

Adapt each item to the project's stack: name the real guards, validators, ORM calls and queues. Each item applies only when the change touches its area. Mark an item **N/A** with a one-line reason instead of forcing it. A failed item is **blocking** unless it says otherwise.

## Secure

- **S1 AuthN**: every new or changed endpoint requires authentication, or states why it is public.
- **S2 AuthZ / IDOR**: a resource read or written by id checks that the caller owns it or has a role for it. Authentication alone is not an ownership check.
- **S3 Input**: every request body, query and param is validated with bounds on enums, lengths, numeric ranges and array sizes.
- **S4 Secrets and PII**: no secret, token, password, payment data or personal data in code, logs, error messages or API responses. Responses select only the fields they need.
- **S5 Money and state**: prices, totals and state come from the server, never from the client. State transitions are checked against the allowed transitions.
- **S6 External input**: webhooks verify signatures. Uploads check type and size. No user input reaches raw SQL, a shell, a redirect URL or unescaped HTML.

## Reliable

- **R1 Atomicity**: writes that must succeed together run in one transaction.
- **R2 Idempotency**: webhooks, payment calls, queue jobs and retryable requests are safe to run twice.
- **R3 Concurrency**: stock, balances, counters and caps change with a conditional update or a row lock, not read-then-write.
- **R4 External calls**: calls to other services have a timeout and a handled failure path that leaves no half-written state.
- **R5 Errors**: errors use specific types with stable codes. No swallowed errors. Unexpected errors reach the global handler.
- **R6 Migrations**: schema changes ship as migrations, stay backward-compatible with the running code, and do not lock large tables.

## Observable

- **O1 Logs**: new flows log failures and key state changes with entity ids, not personal data.
- **O2 Diagnosable failures**: a failed job or external call logs enough to find the cause without a debugger.
- **O3 Not noisy** (should-fix): no logs in tight loops, and no full request or response bodies.

## Scalable

- **C1 Bounded reads**: list reads paginate or have a cap. No unbounded queries on growing tables.
- **C2 No N+1**: no query inside a loop over rows.
- **C3 Indexes**: new filters, sorts and unique lookups on growing tables have an index.
- **C4 Heavy work off the request path** (should-fix): mail, media processing and slow external calls run in a background job.

## Maintainable

- **M1 Tests**: new behavior has tests at the agreed seam. Every bug fix has a regression test that fails before the fix.
- **M2 Conventions**: the change follows the project's instruction files and ADRs.
- **M3 Types** (should-fix): shared contracts live in one place. No untyped escapes that hide a real mismatch.
- **M4 Scope** (should-fix): no dead code, speculative abstraction or unrelated refactors.

## Known baseline gaps

<repo-wide gaps, such as no CI or no tracing. Do not fail a change for missing repo-wide infrastructure; fail it only for what the change itself should have done.>

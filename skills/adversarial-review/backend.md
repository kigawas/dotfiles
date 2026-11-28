# Backend scope

The attack checklist for a diff that touches services, APIs, data models,
background jobs, migrations, deploy configuration, or the tests of any of these.
Read it with [REVIEWER.md](REVIEWER.md), which it extends.

## Attack checklist

- **Data exposure and auth bypass**: for every returned or rendered value, trace
  the permission that gates it. Check what each guard actually enforces, not what
  its name suggests, and check the method resolution order where mixins meet
  local overrides. Endpoints are addressable without any UI linking to them:
  hand-crafted URLs, degenerate query parameters, IDs of excluded objects.
- **Shown versus enforced**: a surface offering an action the backend refuses, or
  withholding one it would allow. When a diff moves either half, check the other:
  the predicate that renders a control, the permission the endpoint enforces, and
  the query behind a form's choices are separate decisions, and they drift.
- **Merged reads**: when one surface unions several sources, verify gating per
  leg; a viewer allowed one leg must never receive another leg's rows, links or
  counts.
- **Retries and side effects**: a side effect that leaves the transaction
  recording it. A transfer sent inside an atomic block whose record write then
  fails stays live while the record rolls back, so a retry pays twice. For every
  retry, redelivery and double submit, ask what it repeats.
- **Concurrency**: check-then-act with no lock or constraint behind it, two
  workers on one row, and a lock taken where the backend ignores it.
- **Money and other ledgers**: a write is proven by the exact change and by what
  must not move. Check rounding, precision, sign and currency.
- **Pagination**: a list read that stops after the first page under-reports a
  balance, a count or a reconciliation, and no error says so.
- **Migrations**: rows that exist only after a post-migrate hook on a fresh
  database, the reverse operation, dependency pins, and agreement with any
  fixture that claims to be the source of truth.
- **Deploy compatibility**: what runs while the new version rolls out.
  - A job queued by the old version and consumed by the new: a renamed task, or
    a parameter added without a default. A schedule entry naming a task that no
    longer exists fails on every tick.
  - An API change a deployed client still calls: a removed or renamed field, a
    changed type or enum value, a new required field, a new refusal of extra
    keys, or an auth or cookie change.
  - Config or secrets the new code reads that the environment does not set yet.

  Name the deploy order the change needs.
- **Leaks through logs and errors**: a secret, token or personal datum in a log
  line, an exception message or an error response.
- **Efficiency**: a new column or `__str__` that queries per row, a query hidden
  in a property, a serializer that queries once per item.

## Runs

- **A migration**: migrate forward and backward against a fresh scratch database.
  A test suite that skips migrations proves nothing about order, seeding or
  reversibility.
- **A test database**: a runner that derives its test database's name from the
  configured one, such as Django's `test_<name>`, takes over a database already
  under that name: depending on its flags it drops and recreates it, often
  without asking, or reuses it (`--keepdb`, pytest-django's `--reuse-db`). That
  database can be the author's kept copy or a concurrent run's, so give the
  configured database a name of your own, as
  [Where you run](REVIEWER.md#where-you-run) step 5 says.
- **An order-dependent failure**: it reproduces deterministically in a sequential
  run with the polluting module first. A failure that passes locally and fails in
  CI is usually this, not nondeterminism.

## Test suites

Beyond [the general checks](REVIEWER.md#tests-that-pass-by-construction):

- **Known defects**: an expected failure (xfail, skip, ignore) whose reason names
  no issue, that is not strict, or that fails in setup rather than on the defect.
  Run it, and read the failure.
- **Data**: rows a test leaves behind; dependence on seed data, test order,
  another test, a live service or the clock; IDs that can collide across runs or
  concurrent runners.
- **Artefacts**: behaviour of a local stand-in (a fake service, a test backend,
  local auth) pinned as the real system's.
- **A shared environment**: a shared stack or database holds other runners'
  evidence too. Beyond a database of your own on a local database server, write
  to one only where the running rules or the brief allow it, and then only
  well-formed data you created yourself; leave shared services running and
  seeded as you found them. Where a finding needs input that would crash a
  shared service, show it from the code instead.
- **Harness changes**: the effect of a fixture or cleanup change on every test
  that uses it.

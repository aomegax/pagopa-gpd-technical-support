# Reconciliation ranges

The API stores durable range requests in Cosmos. The separate persistent worker discovers
`CREATED` and `RUNNING` ranges for its environment and processes one day at a time.
Creating a request does not create Kubernetes Jobs or start work in the HTTP process.
The worker must be deployed and running for a newly persisted range to advance.

## Create a range

`POST /internal/position-status-reconciliation/ranges`

Required header: `Idempotency-Key`, 1–128 visible ASCII characters without spaces.
Generate one key per intended range and retain it across HTTP retries.

```json
{
  "from": "2026-10-01",
  "to": "2026-10-03",
  "serviceTypes": ["GPD", "WISP"]
}
```

Dates are inclusive. Existing date validation and the minimum processing delay apply.
The daily API maximum processing window does not limit a range: each submission covers one day.
The environment comes from server configuration, not the payload.

A successful call returns HTTP `202` and the persisted progress snapshot, including
`executionId`, `status`, dates, normalized service types and day counters.
`Location` is a relative URI such as `ranges/<executionId>`: resolve it against the POST
request URI to preserve any API gateway path prefix.
A `202` acknowledges persistence; the worker may already have advanced the range by then.

The same key with the same dates and normalized service types returns the same range in
its current state. Service order and duplicate services do not create a new range.
The same key with different parameters returns `409`. A completed, failed or blocked range
is returned as-is: repeating the POST does not reset or resume it.

The range API does not expose `force`. Every daily HTTP submission explicitly sends
`"force": false` to avoid forcibly rerunning an existing daily reconciliation during
retries or recovery. A new range key also does not force daily reprocessing.

## Read progress

`GET /internal/position-status-reconciliation/ranges/{executionId}` returns HTTP `200` and
the current snapshot. `completedDays` and `remainingDays` describe checkpoint progress.
`lastError` is an empty object when absent; otherwise it contains the persisted stop details.
Lease ownership, dispatch internals, Cosmos metadata and day checkpoint documents are not
part of this response. Unknown IDs and ranges from another environment return `404`;
malformed IDs return `400`.

## API publication

Both the application OpenAPI and the APIM OpenAPI template include these operations.
Deploying application code alone does not publish new APIM operations: the API infrastructure
must also be updated through the normal delivery process. The existing gateway access policy applies.

## Generate OpenAPI contracts

Run from the repository root:

```shell
mvn -Dtest=OpenApiGenerationTest test
```

The test uses the daily and range controllers to generate both `openapi/openapi.json`
and `infra/api/gpd-technical-support/v1/_openapi.json.tpl`. The APIM template differs
only in its parameterized server URL (`https://${host}/gpd-technical-support`).
The shared `springdoc.api-docs.version=OPENAPI_3_0` application setting also applies
at runtime. Schema annotations on the response model preserve nullable dates.
The generation fails before writing files if either range operation, the daily operation,
the OpenAPI 3.0 dialect or the expected nullable date schemas are missing.
Commit both generated files together with changes to controllers or API models;
do not edit either contract manually.

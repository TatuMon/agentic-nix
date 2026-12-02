---
name: bruno-yaml
description: Use when creating, editing, reviewing, or troubleshooting Bruno/OpenCollection YAML files, including opencollection.yml, collection.yml, environments/*.yml, and HTTP request *.yml files.
metadata:
  source: https://github.com/bruno-collections/ai-assistant-prompts
  format: OpenCollection YAML
---

# Bruno YAML / OpenCollection

Use this skill for Bruno collections stored as YAML. It is based on the
official [Bruno AI Assistant Prompts](https://github.com/bruno-collections/ai-assistant-prompts)
and the OpenCollection specification.

## Scope and format

- Prefer the OpenCollection YAML format (`.yml`) over legacy `.bru` for new
  work.
- A collection root **must** contain `opencollection.yml`; its first line is
  `opencollection: 1.0.0`.
- Use the `.yml` extension, not `.yaml`.
- Do not place request-level `http:` data in `opencollection.yml`.
- Preserve the collection's existing layout, naming, variables, and auth
  conventions before adding files.

## Collection layout

```text
collection/
├── opencollection.yml
├── collection.yml              # optional collection settings
├── environments/
│   ├── development.yml
│   └── production.yml
└── auth/
    └── Login.yml               # individual request
```

Minimal root:

```yaml
opencollection: 1.0.0

info:
  name: My API
```

## HTTP request structure

Each request is a separate `.yml` file. Use `info`, `http`, optional
`runtime`, and optional `settings`.

```yaml
info:
  name: Get profile
  type: http
  seq: 1

http:
  method: GET
  url: "{{baseUrl}}/api/auth/me"
  headers:
    - name: accept
      value: application/json
  auth:
    type: bearer
    token: "{{authToken}}"

runtime:
  scripts:
    - type: tests
      code: |-
        test("Returns the authenticated user", function() {
          expect(res.status).to.equal(200);
          expect(res.body).to.have.property("id");
        });

settings:
  encodeUrl: true
```

## Environments and secrets

Use variables for environment-specific values. Never put real credentials,
tokens, or secrets in committed collection files.

```yaml
name: development
variables:
  - name: baseUrl
    value: http://localhost:3000
    enabled: true
    secret: false
    type: text
  - name: authToken
    value: ""
    enabled: true
    secret: true
    type: text
```

Reference values with `{{variableName}}`. Use `secret: true` for credentials.

## Scripts and tests

- Put scripts in `runtime.scripts`, never at the document root.
- Valid script types include `before-request`, `after-response`, and `tests`.
- Use Bruno APIs: `bru.getVar`, `bru.setVar`, `bru.getEnvVar`,
  `bru.setEnvVar`, `bru.interpolate`, and `bru.setNextRequest`.
- Assert behavior with Chai-style `test()` and `expect()`; verify status,
  response shape, and relevant contracts.

```yaml
runtime:
  scripts:
    - type: before-request
      code: |-
        if (!bru.getEnvVar("authToken")) {
          throw new Error("authToken environment variable is required");
        }
    - type: tests
      code: |-
        test("Successful response", function() {
          expect(res.status).to.equal(200);
        });
```

## Working protocol

1. Read `opencollection.yml` and nearby request/environment files first.
2. Match existing conventions; do not invent URLs, payloads, headers, or
   response schemas. Obtain them from the API contract or source code.
3. Add minimal, meaningful tests for the request's success and expected
   failure behavior when the contract is known.
4. Keep development and production values separate; avoid leaking secrets.
5. After editing, inspect YAML structure and variable references for
   consistency. Do not run Bruno or any build unless explicitly requested.

## Official references

- Prompts: https://github.com/bruno-collections/ai-assistant-prompts
- OpenCollection: https://spec.opencollection.com/
- Bruno docs: https://docs.usebruno.com/

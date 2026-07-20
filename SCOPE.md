# SCOPE — terraform-servicenow-scripted-rest-api

## Design intent
Manages an inbound scripted REST API (sys_ws_definition) and its resources (sys_ws_operation) — custom web-service endpoints exposed by the instance. Each resource declares an HTTP method and a relative path and is gated by ACLs/roles (terraform-servicenow-role) for least-privilege access.

## In scope
- **`servicenow_scripted_rest_api.this`** — the scripted REST API definition (sys_ws_definition); the keystone, named `this`.
- `servicenow_scripted_rest_resource` — API resources/operations (sys_ws_operation) — `for_each` map; reference the API.

## Out of scope / consumed by sys_id
- ACLs/roles protecting the endpoint (terraform-servicenow-role; consumed by name/sys_id).

## Consumes
| Input | Type | Source module |
|---|---|---|
| `scope` | string | terraform-servicenow-application — the scope the API belongs to |
| `enforce_acl` | string | terraform-servicenow-role — role/ACL name(s) required to call the endpoint (least-privilege) |

## Required ServiceNow roles
| Role | Required for | Notes |
|---|---|---|
| `web_service_admin` | Create/manage scripted REST APIs and resources | Narrowest role for inbound web-service definitions. |

## ServiceNow Prerequisites
- Target application scope decided.
- Roles that gate the endpoint exist (terraform-servicenow-role) — default to requiring an explicit role.

## Emits
| Output | Description | Consumed by |
|---|---|---|
| `sys_id` | sys_id of the scripted REST API (instance-specific) — **primary output** | Imports, references |
| `name` / `service_id` | API name and base path identifier | Consumers calling the endpoint |
| `base_uri` / `namespace` | Computed base path and namespace | Documentation, client wiring |
| `resource_sys_ids` | Map of resource key -> sys_id | Audit, imports |
| `resource_operation_uris` | Map of resource key -> resolved operation URI | Client wiring, smoke tests |

## Provider gotchas
- `http_method` and the relative path are validated/closed — confirm legal values against the provider.
- An endpoint without an ACL/required role is effectively public — require a role by default.
- Resources reference the API by sys_id — API before resources.
- `sys_id` is instance-specific.
- `service_id` is effectively immutable once consumers depend on the public base path it produces.

## Secure-by-default decisions
- **Per-resource authentication/ACL gates default `true`.** `requires_authentication` and `requires_acl_authorization` are born `true` on every `resources` entry. *Opt-out:* set either to `false` per resource — an explicit, reviewable public/unauthorized endpoint.
- **API-wide and per-resource `enforce_acl`.** References role/ACL names produced by `terraform-servicenow-role`. *Opt-out:* leave `enforce_acl` `null` only for a deliberately public API, paired with disabled per-resource gates.
- **Scoped, not Global.** `scope` targets an explicit `sys_scope`; each resource may override it but falls back to the module-level scope. *Opt-out:* leave `scope = null` to use the caller's current scope — document the choice.
- **`requires_snc_internal_role` off by default** (`false`); enable only when a resource genuinely needs the SNC Internal Role.
- **Secrets out of band.** The module manages web-service metadata only (`operation_script`, paths, methods) — no private keys, passwords, or tokens flow through variables, state, or outputs.

## Design decisions
- API + resources are one module (an API is useless without operations).
- Endpoints default to requiring an explicit role — secure-by-default for inbound surface.

---
> Module type: **composite** (2 resources). Provider: `tylerhatton/servicenow` = 0.11.0. Keystone backing table: `sys_ws_definition`. Authored against the live v0.11.0 schema; `sys_id` is instance-specific.

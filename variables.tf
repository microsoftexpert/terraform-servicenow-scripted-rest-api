###############################################################################
# tf_mod_servicenow_scripted_rest_api — variables
#
# Composite module: a scripted REST API definition (sys_ws_definition) — the
# keystone, named `this` — plus its resources/operations (sys_ws_operation),
# rendered as a `for_each` map.
#
# Variable order follows the house standard:
# 1. primary identity (name)
# 2. optional configuration of the keystone API
# 3. application scope
# 4. child collections (resources) last
###############################################################################

# ─── 1. Primary identity ────────────────────────────────────────────────────

variable "name" {
 description = <<-EOT
 The name of the scripted REST API (sys_ws_definition). Appears in the API
 documentation. This is the human-readable display name, not the URI segment
 (see `service_id` for the path identifier).
 EOT
 type = string

 validation {
 condition = length(trimspace(var.name)) > 0
 error_message = "name must be a non-empty string."
 }
}

# ─── 2. Optional keystone API configuration ─────────────────────────────────

variable "service_id" {
 description = <<-EOT
 The API identifier used to distinguish this API in URI paths
 (/api/<namespace>/<service_id>). Must be unique within the API namespace.
 Leave null to let ServiceNow derive it from the name.

 > ⚠️ Changing `service_id` changes the public base path callers use — treat
 > it as effectively immutable once consumers depend on the endpoint.
 EOT
 type = string
 default = null
}

variable "short_description" {
 description = "Short description of the API. Appears in the API documentation."
 type = string
 default = null
}

variable "active" {
 description = <<-EOT
 Activates the API. Inactive APIs cannot serve requests. Defaults to `true`
 (a managed API is intended to be live); set `false` to stage a definition
 before exposing it.
 EOT
 type = bool
 default = true
}

variable "doc_link" {
 description = "Optional URL linking to static documentation about the API."
 type = string
 default = null
}

variable "consumes" {
 description = <<-EOT
 Default supported request (input) formats for the API, e.g.
 "application/json,application/xml". Leave null to inherit the platform
 default. Individual resources may override this.
 EOT
 type = string
 default = null
}

variable "produces" {
 description = <<-EOT
 Default supported response (output) formats for the API, e.g.
 "application/json,application/xml". Leave null to inherit the platform
 default. Individual resources may override this.
 EOT
 type = string
 default = null
}

variable "enforce_acl" {
 description = <<-EOT
 The ACL(s) to enforce when accessing this API's resources, as a
 comma-separated list of ACL record names. Individual resources may override
 this value. Reference ACL names produced by `tf_mod_servicenow_role`.

 > 🔒 Secure-by-default: this is the API-wide ACL gate. Per-resource
 > enforcement is additionally controlled by `requires_authentication` and
 > `requires_acl_authorization` on each resource (both default `true`). An
 > endpoint with no required role and ACL enforcement disabled is effectively
 > public — leave the resource-level gates on unless you intend a public API.
 EOT
 type = string
 default = null
}

variable "protection_policy" {
 description = <<-EOT
 Determines how application files are protected when downloaded or installed.
 One of "" (no protection), "read" (read-only) or "protected". Leave null to
 let the platform apply its default.
 EOT
 type = string
 default = null

 validation {
 condition = var.protection_policy == null || contains(["", "read", "protected"], var.protection_policy)
 error_message = "protection_policy must be null or one of: \"\" (empty), read, protected."
 }
}

# ─── 3. Application scope ────────────────────────────────────────────────────

variable "scope" {
 description = <<-EOT
 The application scope (sys_scope sys_id) this API and its resources belong
 to — typically `module.application.sys_id` from `tf_mod_servicenow_application`.

 > 🔒 Secure-by-default: configuration should land in an explicit *scoped
 > application*, never silently in Global. Leave null only when you
 > deliberately intend the caller's current scope; document that choice.
 > Each resource may override this via its own `scope` field.
 EOT
 type = string
 default = null
}

variable "timeouts" {
 description = <<-EOT
 Optional operation timeouts for the API record (sys_ws_definition).
 {
 create = optional(string) # e.g. "5m"
 update = optional(string) # e.g. "5m"
 }
 Leave null to use the provider defaults.
 EOT
 type = object({
 create = optional(string)
 update = optional(string)
 })
 default = null
}

# ─── 4. Child collection — API resources / operations (sys_ws_operation) ─────

variable "resources" {
 description = <<-EOT
 Scripted REST resources (operations) exposed by this API, keyed by a stable
 caller-supplied string. Rendered with `for_each` and wired to the keystone
 API by sys_id. Each object:
 {
 name = string # resource display name (required)
 http_method = string # GET|POST|PUT|PATCH|DELETE (required, upper-case)
 operation_script = string # server-side script implementing the resource (required)
 relative_path = optional(string) # path under the base URI, e.g. "/items/{id}"
 web_service_version = optional(string) # parent API version this resource targets
 active = optional(bool, true) # inactive resources cannot serve requests
 requires_authentication = optional(bool, true) # 🔒 require an authenticated caller
 requires_acl_authorization = optional(bool, true) # 🔒 enforce ACLs on access
 requires_snc_internal_role = optional(bool, false) # require the SNC Internal Role (rarely needed)
 enforce_acl = optional(string) # comma-separated ACL names; overrides the API value
 consumes = optional(string) # request formats; overrides the API value
 produces = optional(string) # response formats; overrides the API value
 protection_policy = optional(string) # "" | read | protected
 request_example = optional(string) # example request body for the docs
 short_description = optional(string) # appears in the API documentation
 scope = optional(string) # overrides the module-level scope
 }

 > 🔒 Secure-by-default: every resource is born requiring authentication AND
 > ACL authorization. Setting either to `false` exposes an unauthenticated /
 > unauthorized endpoint — an explicit, reviewable opt-out.
 EOT
 type = map(object({
 name = string
 http_method = string
 operation_script = string
 relative_path = optional(string)
 web_service_version = optional(string)
 active = optional(bool, true)
 requires_authentication = optional(bool, true)
 requires_acl_authorization = optional(bool, true)
 requires_snc_internal_role = optional(bool, false)
 enforce_acl = optional(string)
 consumes = optional(string)
 produces = optional(string)
 protection_policy = optional(string)
 request_example = optional(string)
 short_description = optional(string)
 scope = optional(string)
 }))
 default = {}

 validation {
 condition = alltrue([
 for k, v in var.resources: contains(["GET", "POST", "PUT", "PATCH", "DELETE"], v.http_method)
 ])
 error_message = "Each resource http_method must be one of (upper-case): GET, POST, PUT, PATCH, DELETE."
 }

 validation {
 condition = alltrue([
 for k, v in var.resources: v.protection_policy == null || contains(["", "read", "protected"], v.protection_policy)
 ])
 error_message = "Each resource protection_policy must be null or one of: \"\" (empty), read, protected."
 }

 validation {
 condition = alltrue([
 for k, v in var.resources: length(trimspace(v.name)) > 0 && length(trimspace(v.operation_script)) > 0
 ])
 error_message = "Each resource requires a non-empty name and operation_script."
 }
}

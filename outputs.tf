###############################################################################
# tf_mod_servicenow_scripted_rest_api — outputs
#
# Primary output is `sys_id` — the 32-char cross-resource reference type and the
# value `terraform import` needs. The `sys_id` is INSTANCE-SPECIFIC.
#
# Adopt an existing API on a given instance with:
# terraform import servicenow_scripted_rest_api.this <sys_id>
###############################################################################

output "sys_id" {
 description = "sys_id of the scripted REST API (sys_ws_definition). Instance-specific; the primary cross-resource reference."
 value = servicenow_scripted_rest_api.this.id
}

output "name" {
 description = "Display name of the scripted REST API."
 value = servicenow_scripted_rest_api.this.name
}

output "service_id" {
 description = "API identifier used in URI paths (/api/<namespace>/<service_id>)."
 value = servicenow_scripted_rest_api.this.service_id
}

output "base_uri" {
 description = "Computed base API path (URI) to access this API."
 value = servicenow_scripted_rest_api.this.base_uri
}

output "namespace" {
 description = "Computed namespace the API belongs to (depends on the application scope)."
 value = servicenow_scripted_rest_api.this.namespace
}

output "resource_sys_ids" {
 description = "Map of resource key -> sys_id (sys_ws_operation). Empty when no resources are defined."
 value = { for k, r in servicenow_scripted_rest_resource.resource: k => r.id }
}

output "resource_operation_uris" {
 description = "Map of resource key -> resolved operation URI (base path + version + relative path)."
 value = { for k, r in servicenow_scripted_rest_resource.resource: k => r.operation_uri }
}

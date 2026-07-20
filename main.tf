###############################################################################
# tf_mod_servicenow_scripted_rest_api — main
#
# A thin, total renderer of the typed inputs onto provider records:
# • keystone servicenow_scripted_rest_api.this (sys_ws_definition)
# • children servicenow_scripted_rest_resource.resource (sys_ws_operation)
#
# Resources reference the API by sys_id (servicenow_scripted_rest_api.this.id),
# so Terraform creates the API before any of its resources automatically.
###############################################################################

# ─── Keystone: the scripted REST API definition ──────────────────────────────
resource "servicenow_scripted_rest_api" "this" {
 name = var.name
 service_id = var.service_id
 short_description = var.short_description
 active = var.active
 doc_link = var.doc_link
 consumes = var.consumes
 produces = var.produces
 enforce_acl = var.enforce_acl
 protection_policy = var.protection_policy
 scope = var.scope

 dynamic "timeouts" {
 for_each = var.timeouts != null ? [var.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 update = try(timeouts.value.update, null)
 }
 }
}

# ─── Children: API resources / operations ─────────────────────────────────────
resource "servicenow_scripted_rest_resource" "resource" {
 for_each = var.resources

 # Wire each resource to the keystone API by sys_id (implicit dependency).
 web_service_definition = servicenow_scripted_rest_api.this.id

 name = each.value.name
 http_method = each.value.http_method
 operation_script = each.value.operation_script

 relative_path = try(each.value.relative_path, null)
 web_service_version = try(each.value.web_service_version, null)
 active = try(each.value.active, null)

 # Secure-by-default gates (default true in the type).
 requires_authentication = try(each.value.requires_authentication, null)
 requires_acl_authorization = try(each.value.requires_acl_authorization, null)
 requires_snc_internal_role = try(each.value.requires_snc_internal_role, null)

 enforce_acl = try(each.value.enforce_acl, null)
 consumes = try(each.value.consumes, null)
 produces = try(each.value.produces, null)
 protection_policy = try(each.value.protection_policy, null)
 request_example = try(each.value.request_example, null)
 short_description = try(each.value.short_description, null)

 # Per-resource scope falls back to the module-level scope when not set.
 scope = each.value.scope != null ? each.value.scope: var.scope
}

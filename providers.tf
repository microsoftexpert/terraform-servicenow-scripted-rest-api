terraform {
 required_version = ">= 1.5.0"

 required_providers {
 servicenow = {
 source = "tylerhatton/servicenow"
 version = "0.11.0" # pin EXACTLY while the provider is pre-1.0
 }
 }
}

# NOTE: This module declares only the provider *requirement*. It intentionally
# configures NO `provider "servicenow" {}` block — the root/caller supplies the
# instance URL and basic-auth credentials (SERVICENOW_INSTANCE_URL / _USERNAME /
# _PASSWORD) from a secret store. A module that configures its own provider
# cannot be composed.

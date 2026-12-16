variable "container_app_environment_certificates" {
  description = <<EOT
Map of container_app_environment_certificates, attributes below
Required:
    - container_app_environment_id
    - name
Optional:
    - certificate_blob_base64
    - certificate_password
    - certificate_password_key_vault_id (with certificate_password_key_vault_secret_name, reads certificate_password from Key Vault instead)
    - certificate_password_key_vault_secret_name (with certificate_password_key_vault_id, reads certificate_password from Key Vault instead)
    - tags
    - certificate_key_vault (block):
        - identity (optional)
        - key_vault_secret_id (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    container_app_environment_id               = string
    name                                       = string
    certificate_blob_base64                    = optional(string)
    certificate_password                       = optional(string)
    certificate_password_key_vault_id          = optional(string)
    certificate_password_key_vault_secret_name = optional(string)
    tags                                       = optional(map(string))
    certificate_key_vault = optional(object({
      identity            = optional(string)
      key_vault_secret_id = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_certificates : (
        (v.certificate_password_key_vault_id == null) == (v.certificate_password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both certificate_password_key_vault_id and certificate_password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_certificates : (
        can(regex("^(/[^/]+/[^/]+)+$", v.container_app_environment_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_certificates : (
        v.certificate_blob_base64 == null || (can(base64decode(v.certificate_blob_base64)))
      )
    ])
    error_message = "must be valid base64"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_certificates : (
        v.certificate_key_vault == null || (v.certificate_key_vault.identity == null || ((contains(["System"], v.certificate_key_vault.identity)) || (can(regex("^(/[^/]+/[^/]+)+$", v.certificate_key_vault.identity)))))
      )
    ])
    error_message = "any of: must be one of: \"System\"; must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_certificates : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 7 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}


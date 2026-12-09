variable "mssql_failover_groups" {
  description = <<EOT
Map of mssql_failover_groups, attributes below
Required:
    - name
    - server_id
    - partner_server (block):
        - id (required)
    - read_write_endpoint_failover_policy (block):
        - grace_minutes (optional)
        - mode (required)
Optional:
    - databases
    - readonly_endpoint_failover_policy_enabled
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                                      = string
    server_id                                 = string
    databases                                 = optional(set(string))
    readonly_endpoint_failover_policy_enabled = optional(bool)
    tags                                      = optional(map(string))
    partner_server = list(object({
      id = string
    }))
    read_write_endpoint_failover_policy = object({
      grace_minutes = optional(number)
      mode          = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.mssql_failover_groups : (
        length(v.partner_server) >= 1
      )
    ])
    error_message = "Each partner_server list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_failover_groups : (
        contains(["Automatic", "Manual"], v.read_write_endpoint_failover_policy.mode)
      )
    ])
    error_message = "must be one of: Automatic, Manual"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_failover_groups : (
        v.read_write_endpoint_failover_policy.grace_minutes == null || (v.read_write_endpoint_failover_policy.grace_minutes >= 60)
      )
    ])
    error_message = "must be at least 60"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_failover_groups : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 7 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}


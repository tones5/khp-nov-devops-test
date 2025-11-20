locals {
  secret_vars_keys        = var.secrets != null ? keys(var.secrets) : []
  secret_vars_values      = var.secrets != null ? values(var.secrets) : []
  secret_vars_as_map      = zipmap(local.secret_vars_keys, local.secret_vars_values)
  sorted_secret_vars_keys = sort(local.secret_vars_keys)
  env_vars_keys           = var.environment != null ? keys(var.environment) : []
  env_vars_values         = var.environment != null ? values(var.environment) : []
  env_vars_as_map         = zipmap(local.env_vars_keys, local.env_vars_values)
  sorted_env_vars_keys    = sort(local.env_vars_keys)
  sorted_secrets_vars = [
    for key in local.sorted_secret_vars_keys :
    {
      name      = key
      valueFrom = lookup(local.secret_vars_as_map, key)
    }
  ]

  sorted_environment_vars = [
    for key in local.sorted_env_vars_keys :
    {
      name  = key
      value = lookup(local.env_vars_as_map, key)
    }
  ]


  # https://www.terraform.io/docs/configuration/expressions.html#null
  final_secrets_vars = length(local.sorted_secrets_vars) > 0 ? local.sorted_secrets_vars : []

  final_environment_vars = length(local.sorted_environment_vars) > 0 ? local.sorted_environment_vars : []

  container_definition = {
    name                  = var.name
    image                 = var.image
    essential             = var.essential
    entrypoint            = var.entrypoint
    command               = var.command
    workingDirectory      = var.workingDirectory
    portMappings          = var.portMappings
    healthCheck           = var.healthCheck
    logConfiguration      = var.logConfiguration
    memory                = var.memory
    cpu                   = var.cpu
    dnsSearchDomains      = []
    dnsServers            = []
    dockerSecurityOptions = []
    secrets               = local.final_secrets_vars
    environment           = local.final_environment_vars
    environmentFiles      = []
    extraHosts            = []
    systemControls        = []
  }

  container_definition_without_null = {
    for k, v in local.container_definition :
    k => v
    if v != null
  }
  json_map = jsonencode(local.container_definition_without_null)
}

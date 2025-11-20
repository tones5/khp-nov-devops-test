locals {

  # Automatically load environment-level variables
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  # Extract the variables we need for easy access
  account_name = local.env_vars.locals.account_name
  account_id   = local.env_vars.locals.account_id
  aws_region   = local.env_vars.locals.aws_region
}

# Generate an AWS provider block
generate "provider" {
  path      = "provider.tf"
  if_exists = "skip"
  contents  = <<EOF
provider "aws" {
  region = "${local.aws_region}"
  assume_role {
    session_name = "terragrunt"
  }
}
EOF
}


# Configure Terragrunt to automatically store tfstate files in an S3 bucket
remote_state {
  backend = "s3"
  config = {
    encrypt                     = true
    bucket                      = "khp-terraform-state-${local.account_name}-${local.account_id}-${local.aws_region}"
    key                         = "${path_relative_to_include()}/terraform.tfstate"
    region                      = local.aws_region
    dynamodb_table              = "terraform_locks"
    encrypt                     = true
    skip_metadata_api_check     = true
    skip_credentials_validation = true
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"

  }
}


inputs = merge(
  local.env_vars.inputs,
)

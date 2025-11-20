locals {
  account_name = "khp-demo-prod"
  account_id   = "12345678910"
  aws_region   = "us-east-1"
  env          = "prod"
  env_type     = "prod"
}

inputs = {
  env      = local.env
  env_type = local.env_type
}

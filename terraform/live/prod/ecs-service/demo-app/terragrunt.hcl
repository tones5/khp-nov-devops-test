
include "root" {
  path = find_in_parent_folders("terragrunt.hcl")
}
terraform {
  source = "${get_parent_terragrunt_dir("root")}//_modules/aws/ecs-service"
}

include "ecs_cluster" {
  path = "../ecs_cluster.hcl"
}

inputs = {
  service_name   = "demo-app"
  command        = ["/bin/bash", "run.sh"]
  container_port = 3000
  desired_count  = 1
  alb_name       = "alb-prod-demo"
  alb_listener_rules = [
    {
      conditions = [{
        host_headers = ["demo.example.com"]
        path_patterns = [
          "/*",
        ]
      }]
      priority = 100
    },
  ]
  health_check_path = "/healthcheck"
  secrets = {
    DUMMRY_SECRET = "arn:aws:secretsmanager:us-east-1:12345678910:secret:/prod/demo-app/DUMMY_SECRET-RRYx7l"
  }
  environment = {
    APP_NAME   = "demo-app"
    APP_ENV    = "prod"
    APP_REGION = "us-east-1"
    APP_PORT   = "3000"
  }
}

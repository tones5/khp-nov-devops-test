inputs = {
  ecs_cluster_arn         = "arn:aws:ecs:us-east-1:12345678910:cluster/khp-prod-demo"
  vpc_id                  = "vpc-0fd11ed2cd8da8b78"
  task_role_arn           = "arn:aws:iam::12345678910:role/role-khp-prod-demo-ecs-task"
  task_execution_role_arn = "arn:aws:iam::12345678910:role/role-khp-prod-demo-ecs-task-execution"
  subnets = [
    "subnet-0c2911c3c0551810b",
    "subnet-0a9f2d6ce35181489",
    "subnet-03bc6d5d0d38e4e93"
  ]
}

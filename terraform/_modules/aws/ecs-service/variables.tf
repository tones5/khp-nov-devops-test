variable "image_tag" {
  default = ""
  type    = string
}
variable "vpc_id" {
  type = string
}
variable "ecs_cluster_arn" {
  type = string
}
variable "subnets" {
  type = list(string)
}
variable "assign_public_ip" {
  type    = bool
  default = false
}

variable "env" {
  description = "staging, prod"
  type        = string
}
variable "service_name" {
  description = "Ecs service name"
  type        = string
}

# Task
variable "command" {
  type        = list(string)
  description = "The command that is passed to the container"
  default     = []
}
variable "entrypoint" {
  type        = list(string)
  description = "The entry point that is passed to the container"
  default     = []
}
variable "task_cpu" {
  type        = number
  description = "CPU Unit for ecs task"
  default     = 256
}

variable "task_memory" {
  type        = number
  description = "Memory in MB for ecs task"
  default     = 512
}

variable "task_role_arn" {
  type        = string
  description = "The ARN of IAM role that allows your Amazon ECS container task to make calls to other AWS services"
  default     = ""
}
variable "task_execution_role_arn" {
  type    = string
  default = ""
}

variable "container_port" {
  type    = number
  default = 80
}

variable "environment" {
  type        = map(string)
  description = "The environment variables to pass to the container. This is a map of string: {key: value}. map_environment overrides environment"
  default     = null
}
variable "secrets" {
  type        = map(string)
  description = "This is a map of string with the name of environment variables and the full arn of SSM or Secrets containing the sensitive data to present to the container."
  default     = null
}

# ECS Service

variable "create_ecs_service" {
  type        = bool
  description = "The condition to run task"
  default     = true
}
variable "desired_count" {
  type        = number
  description = "The number of instances of the task definition to place and keep running"
  default     = 0
}


variable "network_mode" {
  type    = string
  default = "awsvpc"
}


variable "requires_compatibilities" {
  type = list(string)
  default = [
    "FARGATE"
  ]
}
variable "launch_type" {
  type    = string
  default = "FARGATE"
}


variable "health_check_grace_period_seconds" {
  type        = number
  description = "Seconds to ignore failing load balancer health checks on newly instantiated tasks to prevent premature shutdown, up to 7200. Only valid for services configured to use load balancers"
  default     = 30
}

variable "alb_name" {
  type    = string
}
variable "alb_listener_rules" {
  type        = any
  description = "A list of load balancer config objects for the ECS service; see [ecs_service#load_balancer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_service#load_balancer) docs"
  default     = []
}

variable "health_check_path" {
  type    = string
  default = "/"
}


variable "tags" {
  type    = map(any)
  default = null
}

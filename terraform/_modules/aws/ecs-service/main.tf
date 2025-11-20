locals {
  image_tag           = var.image_tag
  prefix              = "khp-${var.env}"
  service_name        = "${local.prefix}-${var.service_name}"
  log_group_name      = local.service_name
  ecr_repository_name = local.service_name
  container_name      = local.service_name
  ecs_load_balancers = length(var.alb_listener_rules) > 0 ? [
    for tg in aws_lb_target_group.this :
    {
      container_name   = local.container_name
      container_port   = var.container_port
      target_group_arn = tg.arn
    }
  ] : []
  tags = var.tags
}

data "aws_region" "current" {}

data "aws_lb" "this" {
  name = var.alb_name
}

# assuming alb has ssl listener  
data "aws_lb_listener" "this" {
  load_balancer_arn = data.aws_lb.this.arn
  port              = 80
}


resource "aws_ecr_repository" "this" {
  name     = local.ecr_repository_name
  tags     = local.tags
  tags_all = local.tags
}

module "container" {
  source = "../ecs-container-definition"
  name   = local.container_name
  image  = "${aws_ecr_repository.this.repository_url}:${local.image_tag}"
  portMappings = [
    for port in distinct([var.container_port]) :
    {
      containerPort = port
      hostPort      = port
      protocol      = "tcp"
    }
    if port > 0
  ]
  cpu    = var.task_cpu
  memory = var.task_memory
  logConfiguration = {
    logDriver = "awslogs"
    options = {
      awslogs-group         = aws_cloudwatch_log_group.this.name
      awslogs-region        = data.aws_region.current.name
      awslogs-stream-prefix = "container"
    }
  }
  secrets     = var.secrets
  environment = var.environment
  command     = var.command
  entrypoint  = var.entrypoint

}


resource "aws_ecs_task_definition" "this" {
  container_definitions = jsonencode([module.container.json_map_object])
  family                = local.service_name
  cpu                   = var.task_cpu
  memory                = var.task_memory
  network_mode          = var.network_mode
  execution_role_arn    = var.task_execution_role_arn
  task_role_arn         = var.task_role_arn == "" ? null : var.task_role_arn

  tags     = local.tags
  tags_all = local.tags
}

resource "aws_ecs_service" "this" {
  count                              = var.create_ecs_service ? 1 : 0
  cluster                            = var.ecs_cluster_arn
  deployment_maximum_percent         = 200
  deployment_minimum_healthy_percent = 100
  desired_count                      = var.desired_count
  enable_ecs_managed_tags            = false
  enable_execute_command             = false
  health_check_grace_period_seconds  = length(var.alb_listener_rules) > 0 ? var.health_check_grace_period_seconds : null
  launch_type                        = var.launch_type
  scheduling_strategy                = "REPLICA"
  name                               = local.service_name
  tags                               = local.tags
  tags_all                           = local.tags
  task_definition                    = "${aws_ecs_task_definition.this.family}:${aws_ecs_task_definition.this.revision}"

  deployment_controller {
    type = "ECS"
  }

  dynamic "load_balancer" {
    for_each = local.ecs_load_balancers
    content {
      container_name   = load_balancer.value.container_name
      container_port   = load_balancer.value.container_port
      target_group_arn = load_balancer.value.target_group_arn
    }
  }
  network_configuration {
    security_groups  = [module.sg.security_group_id]
    subnets          = var.subnets
    assign_public_ip = var.assign_public_ip
  }
  timeouts {}

}

resource "aws_lb_target_group" "this" {
  count                         = var.alb_name != "" ? 1 : 0
  deregistration_delay          = 300
  load_balancing_algorithm_type = "round_robin"
  name                          = substr("${local.service_name}${var.alb_name}", 0, 32)
  port                          = var.container_port
  protocol                      = "HTTP"
  protocol_version              = "HTTP1"
  slow_start                    = 0
  tags                          = local.tags
  tags_all                      = local.tags
  target_type                   = "ip"
  vpc_id                        = var.vpc_id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 25
    matcher             = "200"
    path                = var.health_check_path
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 20
    unhealthy_threshold = 2
  }

  stickiness {
    cookie_duration = 86400
    enabled         = false
    type            = "lb_cookie"
  }
}

resource "aws_lb_listener_rule" "this" {
  count        = var.alb_name != "" ? length(var.alb_listener_rules) : 0
  listener_arn = data.aws_lb_listener.this.arn
  priority     = lookup(var.alb_listener_rules[count.index], "priority", null)

  # forward actions
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[0].arn
  }

  # Path Pattern condition
  dynamic "condition" {
    for_each = [
      for condition_rule in var.alb_listener_rules[count.index].conditions :
      condition_rule
      if length(lookup(condition_rule, "path_patterns", [])) > 0
    ]

    content {
      path_pattern {
        values = condition.value["path_patterns"]
      }
    }
  }

  # Host header condition
  dynamic "condition" {
    for_each = [
      for condition_rule in var.alb_listener_rules[count.index].conditions :
      condition_rule
      if length(lookup(condition_rule, "host_headers", [])) > 0
    ]

    content {
      host_header {
        values = condition.value["host_headers"]
      }
    }
  }
  # http header condition
  dynamic "condition" {
    for_each = [
      for condition_rule in var.alb_listener_rules[count.index].conditions :
      condition_rule
      if length(lookup(condition_rule, "http_headers", {})) > 0
    ]

    content {
      http_header {
        http_header_name = condition.value["http_headers"]["name"]
        values           = condition.value["http_headers"]["values"]
      }
    }
  }
  # http request method condition
  dynamic "condition" {
    for_each = [
      for condition_rule in var.alb_listener_rules[count.index].conditions :
      condition_rule
      if length(lookup(condition_rule, "http_request_method", [])) > 0
    ]

    content {
      http_request_method {
        values = condition.value["http_request_method"]
      }
    }
  }

}

resource "aws_cloudwatch_log_group" "this" {
  name = local.log_group_name
}

module "sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "4.17.2"
  name            = "sgr-ecs-${local.service_name}"
  description     = "sgr-ecs-${local.service_name}"
  vpc_id          = var.vpc_id
  use_name_prefix = false

  egress_with_cidr_blocks = [
    {
      rule        = "all-all"
      cidr_blocks = "0.0.0.0/0"
      description = ""
    },
  ]

  ingress_with_source_security_group_id = concat(
    [
      for sg in data.aws_lb.this.security_groups :
      {
        from_port   = var.container_port
        to_port     = var.container_port
        protocol    = "tcp"
        source_security_group_id = sg
        description              = "Ingress from the public ALB"
      }

    ],
  )

}
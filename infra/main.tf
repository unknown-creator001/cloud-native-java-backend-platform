terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
provider "aws" {
  region = var.region
}
variable "region" {
  type    = string
  default = "ap-southeast-1"
}
variable "vpc_id" {
  type        = string
  description = "Existing VPC ID; do not create public infrastructure automatically."
}
variable "private_subnet_ids" {
  type        = list(string)
  description = "Existing private subnets with ECR and CloudWatch network access."
}
variable "image_uri" {
  type        = string
  description = "Pushed, preferably digest-pinned container image URI."
}
variable "desired_count" {
  type    = number
  default = 0
  validation {
    condition     = var.desired_count >= 0 && var.desired_count <= 2 && floor(var.desired_count) == var.desired_count
    error_message = "Choose an integer between zero and two for this lab."
  }
}
resource "aws_ecr_repository" "platform" {
  name                 = "java-learning-platform"
  image_tag_mutability = "IMMUTABLE"
  image_scanning_configuration {
    scan_on_push = true
  }
}
resource "aws_cloudwatch_log_group" "platform" {
  name              = "/ecs/java-learning-platform"
  retention_in_days = 7
}
resource "aws_ecs_cluster" "platform" {
  name = "java-learning-platform"
}
data "aws_iam_policy_document" "ecs_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}
# Execution role pulls the image and writes logs. The application itself has no AWS IAM permissions.
resource "aws_iam_role" "execution" {
  name               = "java-learning-platform-execution"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume.json
}
resource "aws_iam_role_policy_attachment" "execution" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}
resource "aws_security_group" "platform" {
  name        = "java-learning-platform-private"
  description = "No ingress by default; HTTPS egress for registry/logs through private networking"
  vpc_id      = var.vpc_id
  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
resource "aws_ecs_task_definition" "platform" {
  family                   = "java-learning-platform"
  requires_compatibilities = ["FARGATE"]
  network_mode            = "awsvpc"
  cpu                     = 256
  memory                  = 512
  execution_role_arn      = aws_iam_role.execution.arn
  container_definitions = jsonencode([{
    name      = "api"
    image     = var.image_uri
    essential = true
    portMappings = [{ containerPort = 8080, protocol = "tcp" }]
    environment = [
      { name = "APP_ENVIRONMENT", value = "aws-lab" },
      { name = "APP_RELEASE", value = "aws-lab" }
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.platform.name
        awslogs-region        = var.region
        awslogs-stream-prefix = "api"
      }
    }
  }])
}
resource "aws_ecs_service" "platform" {
  name            = "java-learning-platform"
  cluster         = aws_ecs_cluster.platform.id
  task_definition = aws_ecs_task_definition.platform.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"
  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [aws_security_group.platform.id]
    assign_public_ip = false
  }
  depends_on = [aws_iam_role_policy_attachment.execution]
}
output "repository_url" {
  value = aws_ecr_repository.platform.repository_url
}

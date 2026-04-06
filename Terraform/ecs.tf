resource "aws_ecr_repository" "app" {
  name = "photo-gallery-backend"
  force_delete = true
}

resource "aws_ecs_cluster" "main" {
  name = "photo-gallery-cluster"
}

resource "aws_ecs_task_definition" "app" {
  family = "photo-gallery-task"
  requires_compatibilities = ["FARGATE"]
  network_mode = "awsvpc"
  cpu = 256
  memory = 512
  execution_role_arn = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
        name = "backend"
        image = "${aws_ecr_repository.app.repository_url}:latest"
        portMappings = [
            {
                containerPort = 80
            }
        ]
        environment = [
            {
                name = "S3_BUCKET"
                value = aws_s3_bucket.photos.bucket
            }
        ]
    }
  ])
}

resource "aws_ecs_service" "app" {
  name = "photo-gallery-service"
  cluster = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count = 1
  launch_type = "FARGATE"

  network_configuration {
    subnets = aws_subnet.gallery_privatesubnet[*].id
    security_groups = [aws_security_group.ecs_sg.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.ecs_tg.arn
    container_name = "backend"
    container_port = 80
  }

  depends_on = [ aws_lb_listener.http ]
}

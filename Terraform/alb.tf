resource "aws_lb" "app_alb" {
  name = "photo-gallery-alb"
  load_balancer_type = "application"
  security_groups = [aws_security_group.alb_sg.id]
  subnets = aws_subnet.gallery_publicsubnet[*].id

  tags = {
    Name = "photo-gallery-alb"
  }
}

resource "aws_lb_target_group" "ecs_tg" {
  name = "photo-gallery-tg"
  port = 80
  protocol = "HTTP"
  vpc_id = aws_vpc.gallery_vpc.id
  target_type = "ip"

  health_check {
    path = "/"
    interval = 30
    timeout = 5
    healthy_threshold = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app_alb.arn
  port = 80
  protocol = "HTTP"

  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.ecs_tg.arn
  }
}


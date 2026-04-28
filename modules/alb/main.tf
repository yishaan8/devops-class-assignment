resource "aws_security_group" "albsg" {
  name   = "albsg"
  vpc_id = var.vpc_id

  ingress {
    from_port= 80
    to_port= 80
    protocol="tcp"
    cidr_blocks=["0.0.0.0/0"]   
  }

  egress {
    from_port= 0
    to_port= 0
    protocol= "-1"
    cidr_blocks=["0.0.0.0/0"]
  }
}

resource "aws_lb" "alb" {
  name = "my-alb"
  load_balancer_type = "application"
  subnets= var.publicsubnets
  security_groups= [aws_security_group.albsg.id]
}
resource "aws_lb_target_group" "tg" {
  name= "my-target-group"
  port= 80
  protocol= "HTTP"
  vpc_id= var.vpc_id

  health_check {
    path="/"
    port="traffic-port"
  }
}
resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.alb.arn
  port= 80
  protocol= "HTTP"

  default_action {
    type="forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}
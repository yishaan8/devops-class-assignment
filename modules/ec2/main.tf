resource "aws_security_group" "ec2sg" {
  name   = "ec2sg"
  vpc_id = var.vpc_id

  ingress {
    from_port=80
    to_port= 80
    protocol="tcp"
    security_groups=[var.alb_sg_id]   
  }

  egress {
    from_port= 0
    to_port= 0
    protocol= "-1"
    cidr_blocks=["0.0.0.0/0"]
  }
}

resource "aws_instance" "first-ec2" {
  ami = var.ami
  instance_type = var.instance_type
  subnet_id= var.privatesubnet1
  vpc_security_group_ids=[aws_security_group.ec2sg.id]

  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install -y nginx
              systemctl start nginx
              systemctl enable nginx
              echo "hello from ec2-first" > /var/www/html/index.html
              EOF
}

resource "aws_instance" "second-ec2" {
  ami= var.ami
  instance_type=var.instance_type
  subnet_id= var.privatesubnet2
  vpc_security_group_ids =[aws_security_group.ec2sg.id]

  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install -y nginx
              systemctl start nginx
              systemctl enable nginx
              echo "hello from ec2-second" > /var/www/html/index.html
              EOF
}
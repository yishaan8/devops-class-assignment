provider "aws" {
  region = var.region
}

terraform {
  backend "s3" {
    bucket= "terraform-project-bucket-classasign"
    key = "terraform-project/terraform.tfstate"
    region= "ap-south-1"
    dynamodb_table = "terraform-project"
  }
}

module "vpc" {
  source = "./modules/vpc"

  vpccidr= var.vpccidr
  publicsubnet1=var.publicsubnet1
  publicsubnet2=var.publicsubnet2
  privatesubnet1=var.privatesubnet1
  privatesubnet2=var.privatesubnet2
}

//application load balancer wil handle the traffic
module "alb" {
  source="./modules/alb"
  vpc_id=module.vpc.vpc_id
  publicsubnets=module.vpc.public_subnet_ids
}

//here two instances are launched 
module "ec2" {
  source = "./modules/ec2"
  ami = var.ami
  instance_type = var.instance_type
  vpc_id = module.vpc.vpc_id
  privatesubnet1=module.vpc.private_subnet_ids[0]
  privatesubnet2=module.vpc.private_subnet_ids[1]
  alb_sg_id = module.alb.alb_sg_id
  
}
resource "aws_lb_target_group_attachment" "ec2attach1" {
  target_group_arn = module.alb.target_group_arn
  target_id = module.ec2.instance_ids[0]
  port= 80
}

resource "aws_lb_target_group_attachment" "ec2attach2" {
  target_group_arn=module.alb.target_group_arn
  target_id= module.ec2.instance_ids[1]
  port= 80
}

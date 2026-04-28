output "instance_ids" {
  value =[
    aws_instance.first-ec2.id,
    aws_instance.second-ec2.id
  ]
}
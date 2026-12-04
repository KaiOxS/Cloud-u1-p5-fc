provider "aws" {
  region = "us-east-1"
}

// CREAR SECURITY GROUP EC2
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2"
  description = "Security Group para mi instancia de Terraform"
  vpc_id      = "vpc-0b00fca964fd3d8d5"
}

// CREAR SECURITY GROUP ELB
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-elb"
  description = "Security Group para mi load balancer de Terraform"
  vpc_id      = "vpc-0b00fca964fd3d8d5"
}

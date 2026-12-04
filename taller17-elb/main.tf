provider "aws" {
  region = "us-east-1"
}

//Security Group para el EC2

resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2"
  description = "Prueba desde terraform"
  vpc_id      = "vpc-0666445141ab6fc0e"
}

//Crear Security Group para el LB

resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb"
  description = "Prueba desde terraform"
  vpc_id      = "vpc-0666445141ab6fc0e"
}
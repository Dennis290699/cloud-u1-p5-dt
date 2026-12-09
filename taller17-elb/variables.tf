# Región de AWS donde se desplegarán los recursos
variable "region" {
  description = "The AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "id de la AMI"
  type        = string
  default     = "ami-0c230065b91270bc6"
}

variable "tipo_instancia" {
  description = "tipo de la instancia"
  type        = string
  default     = "t2.micro"
}

variable "nombre_llave" {
  description = "nombre de la llave"
  type        = string
  default     = "mi-primera-llaves-dt"
}

variable "cantidad_instancias" {
  description = "Cantidad de instancias"
  type        = number
  default     = 3
}

variable "vpc_id" {
  type    = string
  default = "vpc-0666445141ab6fc0e"
}

variable "subnets_ids" {
  type    = list(string)
  default = ["subnet-0d74946ca46f3aee7", "subnet-02ac5dc3ae2467a28", "subnet-0537604c720b9d4d7", "subnet-0b83b2ecb29545498", "subnet-0fa8f0ce3ef67a242", "subnet-0b5b4a3223d652fca"]
}

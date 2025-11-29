variable "aws_region" {
  default = "ap-south-1"
}

variable "key_name" {
  default = "strapi"
}

variable "public_key_path" {
  default = "../strapi.pub"
}

variable "ami" {
  default = "ami-02b8269d5e85954ef"
}

variable "instance_type" {
  default = "t2.medium"
}

variable "allowed_ssh_cidr" {
  default = "0.0.0.0/0"
}

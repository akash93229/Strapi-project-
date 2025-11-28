variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "key_name" {
  description = "Key pair name to create/use for EC2"
  type        = string
  default     = "strapi-key"
}

variable "public_key_path" {
  description = "Path to your SSH public key file (e.g. ~/.ssh/id_rsa.pub)"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH (for safety set to your IP e.g. 203.0.113.4/32)"
  type        = string
  default     = "0.0.0.0/0"
}

variable "instance_type" {
  description = "EC2 instance type (free tier)"
  type        = string
  default     = "t2.micro"
}

variable "ami" {
  description = "Amazon Linux 2 AMI (us-east-1 default) - replace if needed for your region"
  type        = string
  default     = "ami-0c02fb55956c7d316"
}

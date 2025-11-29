resource "aws_key_pair" "deployer" {
  key_name   = "strapi-tf"
  public_key = file(var.public_key_path)
} 
resource "aws_security_group" "strapi_sg" {
  name = "strapi-sg-tf" 

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
    description = "SSH"
  }

  ingress {
    from_port   = 1337
    to_port     = 1337
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Strapi"
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "strapi" {
  ami                    = var.ami
  instance_type          = var.instance_type
  key_name               = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.strapi_sg.id]

  user_data = file("${path.module}/install-strapi.sh")

  tags = {
    Name = "StrapiServer"
  }

  provisioner "local-exec" {
    command = "echo 'EC2 instance created. Public IP: ${self.public_ip}'"
  }
}

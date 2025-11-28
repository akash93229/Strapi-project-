output "strapi_public_ip" {
  description = "Public IP of the Strapi EC2 instance"
  value       = aws_instance.strapi.public_ip
}

output "strapi_url" {
  description = "URL to access Strapi Admin Panel"
  value       = "http://${aws_instance.strapi.public_ip}:1337/admin"
}

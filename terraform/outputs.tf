output "instance_id" {
  description = "EC2 Instance ID"
  value       = aws_instance.hello_ec2.id
}

output "public_ip" {
  description = "EC2 Public IP"
  value       = aws_instance.hello_ec2.public_ip
}

output "ssh_command" {
  description = "SSH connection command"
  value       = "ssh -i ~/.ssh/hello-world-key ec2-user@${aws_instance.hello_ec2.public_ip}"
}
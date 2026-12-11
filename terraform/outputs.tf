output "public_ip" { value = aws_eip.web.public_ip }
output "instance_id" { value = aws_instance.web.id }
output "bucket" { value = aws_s3_bucket.artifacts.id }
output "deploy_role_arn" { value = aws_iam_role.deploy.arn }

variable "region" { default = "eu-west-1" }
variable "ssh_cidr" { description = "Your public IP as x.x.x.x/32" }
variable "ssh_public_key" { description = "Contents of your .pub file" }
variable "github_repo" { description = "owner/repo allowed to deploy" }

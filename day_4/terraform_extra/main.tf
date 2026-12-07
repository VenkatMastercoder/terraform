terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "ap-south-2"
}

variable "environment" {
  default = "prod"
}

variable "ami" {
  description = "AMI id for the EC2 instances (replaces the value read from Vault)"
  type        = string
}

# ---------------------------------------------------------------
# Loop 1: count  +  Conditionals (ternary: condition ? true : false)
# ---------------------------------------------------------------
resource "aws_instance" "instance_creation" {
  count = 3

  ami = var.ami

  # Conditional: bigger instance for prod
  instance_type = var.environment == "prod" ? "t3.large" : "t3.small"

  # Conditional: detailed monitoring only in prod
  monitoring = var.environment == "prod" ? true : false

  tags = {
    # count.index gives 0, 1, 2
    Name = "terrafrom-ec2-${count.index}"
  }
}

# ---------------------------------------------------------------
# Loop 2: for_each  +  Function: toset()
# ---------------------------------------------------------------
resource "aws_s3_bucket" "bucket" {
  for_each = toset(["dev", "qa", "prod"])

  # each.key is the current item in the set
  bucket = "${each.key}-bucket-demo-1234-b6"
}

# ---------------------------------------------------------------
# Outputs: for expressions + more functions
# ---------------------------------------------------------------
output "instance_names" {
  # for expression (loop) building a list
  value = [for i in aws_instance.instance_creation : i.tags["Name"]]
}

output "bucket_names_upper" {
  # for expression building a map, with upper() function
  value = { for k, b in aws_s3_bucket.bucket : k => upper(b.bucket) }
}

output "bucket_count" {
  # length() function
  value = length(aws_s3_bucket.bucket)
}

terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }

    vault = {
      source = "hashicorp/vault"
    }
  }
}

provider "aws" {
  region = "ap-south-2"
}

provider "vault" {

  address = "http://16.113.150.213:8200"
  skip_child_token = true

  auth_login {
    path = "auth/approle/login"
    parameters = {
      role_id = "7721bb84-a8ab-e1c3-bf36-3a36be59063a"
      secret_id = "39457b64-8594-be9a-5faf-2a58093fed15"
    }
  }
}

data "vault_kv_secret_v2" "ec2" {
  mount = "secret"
  name  = "ec2"
}

# Use the Vault secret to create infra:
# data.vault_kv_secret_v2.ec2.data is a map of the key/values stored in secret/ec2
resource "aws_instance" "instance_creation" {
  ami           = data.vault_kv_secret_v2.ec2.data["ami"] # read "ami" key from Vault
  instance_type = "t3.small"

  tags = {
    Name = "terraform-vault-ec2"
  }
}

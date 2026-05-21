terraform {
  backend "s3" {
    bucket         = "tienda-tech-terraform-state-JP"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}

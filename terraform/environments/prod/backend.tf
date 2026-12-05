# Backend blocks cannot use variables, so values are literal.
# Bucket and table are created by scripts/bootstrap-state.sh (PETPLAT-2).
terraform {
  backend "s3" {
    bucket         = "petclinic-terraform-state-521681798359"
    key            = "petclinic/prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "petclinic-terraform-locks"
    encrypt        = true
  }
}

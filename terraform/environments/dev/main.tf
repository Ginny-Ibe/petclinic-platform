locals {
  name_prefix = "${var.project}-${var.environment}"

  common_tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# Module calls are added as each epic is implemented:
#   E-2 vpc, E-3 eks, E-4 ecr, E-5 rds, E-6 dns, E-7 secrets

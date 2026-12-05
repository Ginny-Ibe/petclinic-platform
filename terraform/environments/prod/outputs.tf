output "environment" {
  description = "Environment this root module manages"
  value       = var.environment
}

output "name_prefix" {
  description = "Prefix used for resource names (petclinic-{env})"
  value       = local.name_prefix
}

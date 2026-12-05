variable "project" {
  description = "Project name"
  type        = string
  default     = "petclinic"
}

variable "tags" {
  description = "Additional tags applied to all resources"
  type        = map(string)
  default     = {}
}

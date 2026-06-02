variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "environment" {
  type    = string
  default = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Must be dev, staging, or prod."
  }
}

variable "project_name" {
  type    = string
  default = "secure-gitops-pipeline"
}

variable "allowed_cidr" {
  type    = string
  default = "0.0.0.0/0"
}

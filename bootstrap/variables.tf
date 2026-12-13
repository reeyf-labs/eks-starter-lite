variable "region" {
  description = "AWS region for the state bucket. Use the same region as your cluster."
  type        = string
  default     = "eu-west-2"
}

variable "project" {
  description = "Short project name, used in resource names and tags."
  type        = string
  default     = "eks-starter"

  validation {
    # Kept short so the bucket name stays under S3's 63-character limit.
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.project))
    error_message = "Use 3 to 20 lowercase letters, numbers or hyphens."
  }
}

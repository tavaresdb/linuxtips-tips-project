variable "project_name" {
  description = "Project name to prefix resources"
  type        = string
  default     = "demo"
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Name      = "demo"
  }
}
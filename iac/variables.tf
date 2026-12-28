variable "project_name" {
  description = "Nome do projeto para prefixar os recursos"
  type        = string
  default     = "demo"
}

variable "common_tags" {
  description = "Tags comuns para todos os recursos"
  type        = map(string)
  default = {
    Name      = "demo"
  }
}
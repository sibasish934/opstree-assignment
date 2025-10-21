variable "namespace" {
  type    = list(string)
  default = ["app", "monitoring", "logging"]
}

variable "grafana_admin_password" {
  type    = string
  default = "admin"
}

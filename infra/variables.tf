variable "image" {
  description = "The full SHA-tagged OCI image of the INF 345 HTTP service"
  type        = string
  default     = "ghcr.io/damirsovetbek008/inf345-project:e0956497ad3cc8f4c9f63bff9e8250dd5461d1dc"
}

variable "internal_port" {
  description = "The port my service listens on inside the container - the contract's PORT"
  type        = number
  default     = 8080
}

variable "host_port" {
  description = "The port on my laptop: http://localhost:<host_port>/healthz"
  type        = number
  default     = 8080
}

variable "restart_policy" {
  description = "What Docker does when my service exits: no, on-failure, always or unless-stopped"
  type        = string
  default     = "no"
}

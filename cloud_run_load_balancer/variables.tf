variable "project" {
  description = "Project ID."
  type = string
}

variable "name" {
  description = "Name of application"
}

variable "region" {
  description = "Region where function is living"
  default = "europe-west4"
}


variable "domain" {
  description = "custom domain to map to"
  default = ""
}

variable "mapping_services" {
  description = "List of paths and service names"
  type = map(object({
    name  = string
    path  = string
    service_name = string
    service_id = string
  }))
  default = {
    client1={ name = "client1", path = "/client1/*", service_id = "gcr.io/cloudrun/client1-app", service_name="client1"},
    client2={ name = "client2", path = "/client2/*", service_id = "gcr.io/cloudrun/client2-app", service_name="client2"}
  }
}

variable "strip_paths" {
  description = "whether or not to strip paths"
  type = bool
  default = false
}

variable "enable_https_redirect" {
  description = "When true, port 80 serves a redirect-only URL map that 301-redirects to HTTPS instead of serving content"
  type        = bool
  default     = true
}

variable "host_mappings" {
  description = "Host-based (subdomain) routing. Each entry gets its own serverless NEG + backend, a host_rule routing all of its paths to that backend, and its domain is added to the managed SSL certificate."
  type = map(object({
    domain       = string
    service_name = string
  }))
  default = {}
}

variable "ssl_certificate_ids" {
  description = "Existing (self-managed) SSL certificates to attach to the HTTPS proxy, as ids or self_links (e.g. projects/<project>/global/sslCertificates/<name>). When non-empty, no Google-managed certificate is created and any existing one is removed. They must cover var.domain and every host_mappings domain."
  type        = list(string)
  default     = []
}

variable "ssl_policy_profile" {
  description = "SSL policy profile for the HTTPS proxy: COMPATIBLE, MODERN or RESTRICTED. Empty (default) attaches no policy, so GCP's default applies (COMPATIBLE, TLS 1.0 minimum, SSL Labs grade B). MODERN with TLS_1_2 gives an A."
  type        = string
  default     = ""
  validation {
    condition     = contains(["", "COMPATIBLE", "MODERN", "RESTRICTED"], var.ssl_policy_profile)
    error_message = "ssl_policy_profile must be \"\", COMPATIBLE, MODERN or RESTRICTED (CUSTOM is not supported by this module)."
  }
}

variable "ssl_policy_min_tls_version" {
  description = "Minimum TLS version when ssl_policy_profile is set: TLS_1_0, TLS_1_1, TLS_1_2 or TLS_1_3."
  type        = string
  default     = "TLS_1_2"
  validation {
    condition     = contains(["TLS_1_0", "TLS_1_1", "TLS_1_2", "TLS_1_3"], var.ssl_policy_min_tls_version)
    error_message = "ssl_policy_min_tls_version must be TLS_1_0, TLS_1_1, TLS_1_2 or TLS_1_3."
  }
}

variable "use_static_ip" {
  description = "Whether to attach a single static IP to the load balancer"
  type        = bool
  default     = false
}

variable "static_ip_name" {
  description = "Optional name for the reserved global static IP"
  type        = string
  default     = ""
}

variable "static_ip_address" {
  description = "Existing global static IP address to use (leave empty to auto-reserve when use_static_ip=true)"
  type        = string
  default     = ""
}

variable "ip_version" {
  description = "IP version for the load balancer (IPV4 or IPV6)"
  type        = string
  default     = "IPV6"
}

variable "enable_dual_stack" {
  description = "When true, provision an additional forwarding rule set on the opposite IP version (IPV4+IPV6)"
  type        = bool
  default     = false
}

variable "secondary_static_ip_name" {
  description = "Optional name for the reserved secondary global static IP used when enable_dual_stack=true"
  type        = string
  default     = ""
}

variable "secondary_static_ip_address" {
  description = "Existing secondary global static IP address to use for dual-stack (leave empty to auto-reserve when use_static_ip=true and enable_dual_stack=true)"
  type        = string
  default     = ""
}
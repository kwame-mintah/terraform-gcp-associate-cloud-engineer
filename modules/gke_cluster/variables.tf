variable "gcp_region" {
  description = <<-EOF
  The location for the resource.

EOF

  type = string
}

variable "gcp_project" {
  description = <<-EOF
  The project that the resource belongs to.

EOF

  type = string
}

variable "gke_cluster_name" {
  description = <<-EOF
  The name of the GKE cluster.

EOF

  type = string
}

variable "gke_cluster_vpc_network" {
  description = <<-EOF
  The VPC network used by the GKE cluster.

EOF

  type = string
}

variable "gke_cluster_subnetwork" {
  description = <<-EOF
  The subnetwork used by the GKE cluster.

EOF

  type = string
}

variable "gke_cluster_service_account_email_address" {
  description = <<-EOF
  The service account email address to be used by GKE cluster.

EOF

  type = string
}

variable "labels" {
  description = <<-EOF
  Labels that will be applied to all resources with a top level labels field or a labels
  field nested inside a top level metadata field.

EOF

  type = map(string)
  default = {
    "created_via" = "module"
  }
}

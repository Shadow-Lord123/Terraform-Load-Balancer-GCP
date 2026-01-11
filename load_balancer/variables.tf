variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "zone" {
  description = "Zone where the VM is deployed"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for all load balancer resources"
  type        = string
}

variable "instance_self_link" {
  description = "Self link of the VM instance"
  type        = string
}

variable "network_self_link" {
  description = "Self link of the VPC network"
  type        = string
}

variable "network_tags" {
  description = "Network tags applied to the VM"
  type        = list(string)
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
}
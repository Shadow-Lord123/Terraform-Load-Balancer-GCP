output "load_balancer_ip" {
  description = "Public IP address of the HTTP Load Balancer"
  value       = google_compute_global_forwarding_rule.http_forwarding_rule.ip_address
}

output "backend_service_name" {
  value = google_compute_backend_service.backend.name
}

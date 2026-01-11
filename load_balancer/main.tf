############################################
# Unmanaged Instance Group
############################################
resource "google_compute_instance_group" "web_ig" {
  name    = "${var.name_prefix}-ig"
  project = var.project_id
  zone    = var.zone
  network = var.network_self_link

  instances = [
    var.instance_self_link
  ]

  named_port {
    name = "http"
    port = 80
  }
}

############################################
# Health Check
############################################
resource "google_compute_health_check" "http" {
  name    = "${var.name_prefix}-hc"
  project = var.project_id

  http_health_check {
    port         = 80
    request_path = "/"
  }
}

############################################
# Backend Service
############################################
resource "google_compute_backend_service" "backend" {
  name                  = "${var.name_prefix}-backend"
  project               = var.project_id
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL"
  timeout_sec           = 10

  health_checks = [
    google_compute_health_check.http.id
  ]

  backend {
    group = google_compute_instance_group.web_ig.self_link
  }
}

############################################
# URL Map
############################################
resource "google_compute_url_map" "url_map" {
  name            = "${var.name_prefix}-url-map"
  project         = var.project_id
  default_service = google_compute_backend_service.backend.self_link
}

############################################
# HTTP Proxy
############################################
resource "google_compute_target_http_proxy" "http_proxy" {
  name    = "${var.name_prefix}-http-proxy"
  project = var.project_id
  url_map = google_compute_url_map.url_map.self_link
}

############################################
# Global Forwarding Rule
############################################
resource "google_compute_global_forwarding_rule" "http_forwarding_rule" {
  name       = "${var.name_prefix}-fw-rule"
  project    = var.project_id
  target     = google_compute_target_http_proxy.http_proxy.self_link
  port_range = "80"
}

############################################
# Firewall Rule (Allow Load Balancer Traffic)
############################################
resource "google_compute_firewall" "allow_lb_http" {
  name    = "${var.name_prefix}-allow-lb-http"
  project = var.project_id
  network = var.network_self_link

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = [
    "130.211.0.0/22",
    "35.191.0.0/16"
  ]

  target_tags = var.network_tags
}

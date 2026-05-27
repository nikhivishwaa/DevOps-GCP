provider "google" {
  project     = "capable-vista-452617-u6"
  credentials = file("capable-vista-452617-u6-0783e8d8fbe7.json")
  region      = var.region
  zone        = var.zone
}


resource "google_compute_network" "my_vpc" {
  name                    = "tf-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "my_subnet" {
  name          = "app-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.my_vpc.id
}


resource "google_compute_router" "nat_router" {
  name    = "tf-nat-router"
  network = google_compute_network.my_vpc.id
  region  = var.region

  bgp {
    asn = 64514
  }
}


resource "google_compute_router_nat" "cloud_nat" {

  name   = "tf-cloud-nat"
  router = google_compute_router.nat_router.name
  region = var.region

  nat_ip_allocate_option = "AUTO_ONLY"

  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}


# resource "google_compute_firewall" "allow_internal" {

#   name    = "allow-internal"
#   network = google_compute_network.my_vpc.name

#   allow {
#     protocol = "tcp"
#   }

#   allow {
#     protocol = "udp"
#   }

#   allow {
#     protocol = "icmp"
#   }

#   source_ranges = [var.subnet_cidr]
# }

resource "google_compute_firewall" "allow_http" {

  name    = "tf-vpc-allow-http"
  network = google_compute_network.my_vpc.name

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["0.0.0.0/0"]

  target_tags = ["nginx"]
}


resource "google_compute_instance_template" "nginx_template" {

  name_prefix  = "nginx-template"
  machine_type = var.machine_type

  disk {
    source_image = "debian-cloud/debian-11"
    auto_delete  = true
    boot         = true
  }

  network_interface {
    network    = google_compute_network.my_vpc.id
    subnetwork = google_compute_subnetwork.my_subnet.id
  }

  metadata_startup_script = file("startup.sh")

  tags = ["nginx"]
}


resource "google_compute_http_health_check" "nginx_health_check" {

  name         = "nginx-health-check"
  request_path = "/"
  port         = 80

  check_interval_sec  = 5
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 2
}


resource "google_compute_target_pool" "nginx_pool" {

  name   = "nginx-target-pool"
  region = var.region

  health_checks = [
    google_compute_http_health_check.nginx_health_check.id
  ]
}


resource "google_compute_instance_group_manager" "nginx_group" {

  name               = "nginx-mig"
  base_instance_name = "nginx"
  zone               = var.zone
  target_size        = var.instance_count

  version {
    instance_template = google_compute_instance_template.nginx_template.id
  }

  target_pools = [
    google_compute_target_pool.nginx_pool.id
  ]
}

resource "google_compute_forwarding_rule" "nginx_lb" {

  name       = "nginx-forwarding-rule"
  region     = var.region
  port_range = "80"
  target     = google_compute_target_pool.nginx_pool.id
}

output "load_balancer_ip" {
  value = google_compute_forwarding_rule.nginx_lb.ip_address
}
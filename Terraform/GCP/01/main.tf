provider "google" {
  project     = "capable-vista-452617-u6"
  credentials = file("capable-vista-452617-u6-0783e8d8fbe7.json")
  region      = var.region
  zone        = var.zone
}

resource "google_compute_instance" "my_instance" {
  name         = "terraform-instance"
  machine_type = "e2-micro"
  zone         = var.zone
  boot_disk {
    initialize_params {
      image = var.os_image
    }
  }
  network_interface {
    network    = google_compute_network.my_vpc.self_link
    subnetwork = google_compute_subnetwork.my_subnet.self_link
    access_config {

    }
  }
}

resource "google_compute_network" "my_vpc" {
  name                    = "tf-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "my_subnet" {
  name           = "app-subnet"
  ip_cidr_range = "192.168.0.0/24"
  region         = var.region
  network        = google_compute_network.my_vpc.id
}

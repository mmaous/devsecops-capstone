resource "oci_core_instance" "sonarqube_instance" {
  availability_domain = var.availability_domain
  compartment_id      = var.compartment_ocid
  display_name        = "srv-devsecops-capstone-01"
  shape               = var.instance_shape

  shape_config {
    ocpus         = var.instance_ocpus
    memory_in_gbs = var.instance_memory_in_gbs
  }

  source_details {
    source_type = "image"
    source_id   = var.image_ocid
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.sonarqube_subnet.id
    display_name     = "vnic-srv-devsecops-capstone-01"
    assign_public_ip = true
  }

  metadata = {
    ssh_authorized_keys = var.ssh_public_key
    user_data           = base64encode(file("${path.module}/cloud-init.yaml"))
  }

  lifecycle {
    ignore_changes = [metadata["user_data"]]
  }

  instance_options {
    are_legacy_imds_endpoints_disabled = true
  }
}

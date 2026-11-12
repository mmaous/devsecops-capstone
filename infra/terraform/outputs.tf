output "instance_ocid" {
  description = "OCID of the SonarQube compute instance"
  value       = oci_core_instance.sonarqube_instance.id
}

output "instance_public_ip" {
  description = "Public IP address of the SonarQube instance"
  value       = oci_core_instance.sonarqube_instance.public_ip
}

output "sonarqube_url" {
  description = "Access URL for the SonarQube web UI and REST API"
  value       = "http://${oci_core_instance.sonarqube_instance.public_ip}:9000"
}

output "vcn_ocid" {
  description = "OCID of the DevSecOps VCN"
  value       = oci_core_vcn.capstone_vcn.id
}

output "subnet_ocid" {
  description = "OCID of the public subnet"
  value       = oci_core_subnet.sonarqube_subnet.id
}

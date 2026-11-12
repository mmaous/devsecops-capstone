resource "oci_core_vcn" "capstone_vcn" {
  compartment_id = var.compartment_ocid
  display_name   = "vcn-devsecops-capstone-01"
  cidr_blocks    = [var.vcn_cidr]
  dns_label      = "vcndevsecopscap"
}

resource "oci_core_internet_gateway" "capstone_igw" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.capstone_vcn.id
  display_name   = "igw-devsecops-capstone-01"
  enabled        = true
}

resource "oci_core_route_table" "capstone_route_table" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.capstone_vcn.id
  display_name   = "rt-devsecops-capstone-public-01"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.capstone_igw.id
  }
}

resource "oci_core_security_list" "sonarqube_security_list" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.capstone_vcn.id
  display_name   = "seclist-devsecops-capstone-sonarqube-01"

  # Outbound: allow all traffic
  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
    stateless   = false
  }

  # Inbound: SSH (Port 22)
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    stateless   = false

    tcp_options {
      min = 22
      max = 22
    }
  }

  # Inbound: SonarQube Web Dashboard & API (Port 9000)
  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    stateless   = false

    tcp_options {
      min = 9000
      max = 9000
    }
  }

  # Inbound: ICMP path MTU discovery
  ingress_security_rules {
    protocol    = "1" # ICMP
    source      = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    stateless   = false

    icmp_options {
      type = 3
      code = 4
    }
  }

  # HTTP (ACME challenge) and HTTPS
  dynamic "ingress_security_rules" {
    for_each = [80, 443]
    content {
      protocol    = "6"
      source      = "0.0.0.0/0"
      source_type = "CIDR_BLOCK"
      stateless   = false

      tcp_options {
        min = ingress_security_rules.value
        max = ingress_security_rules.value
      }
    }
  }
}

resource "oci_core_subnet" "sonarqube_subnet" {
  compartment_id    = var.compartment_ocid
  vcn_id            = oci_core_vcn.capstone_vcn.id
  cidr_block        = var.subnet_cidr
  display_name      = "subnet-devsecops-capstone-sonarqube-01"
  dns_label         = "srv01"
  route_table_id    = oci_core_route_table.capstone_route_table.id
  security_list_ids = [oci_core_security_list.sonarqube_security_list.id]

  prohibit_public_ip_on_vnic = false
}

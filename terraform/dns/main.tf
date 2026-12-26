resource "adguard_rewrite" "haproxy" {
  for_each = toset([
    "ceph",
  ])
  domain = "${each.value}.nahsi.dev"
  answer = "10.2.1.1"
}

resource "adguard_rewrite" "npm" {
  for_each = toset([
    "npm",
    "adguard",
    "unifi",
    "ha",
    "ma",
    "power-panel",
    "proxmox",
    "ipmi",
    "scrutiny",
    "rustfs",
  ])
  domain = "${each.value}.nahsi.dev"
  answer = "10.2.1.4"
}

resource "adguard_rewrite" "unifi_telemetry" {
  domain = "trace.svc.ui.com"
  answer = "0.0.0.0"
}

resource "adguard_rewrite" "truenas" {
  for_each = toset([
    "nfs.local",
    "nfs.lan",
    "s3.nahsi.dev",
    "truenas.nahsi.dev",
  ])
  domain = each.key
  answer = "10.2.10.41"
}

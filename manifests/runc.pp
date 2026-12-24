# @summary runc, the OCI runtime from the OS repositories
#
# runc spawns containers according to the OCI specification; Podman uses it.
#
# Not for a host that runs Docker CE from `dockerinstall::install`: its `containerd.io` package
# bundles runc and conflicts with and obsoletes the OS `runc` package (see `dockerinstall::podman`).
#
# @param package_name
#   The OS package to manage.
# @param ensure
#   Package state or version: `installed`, `latest`, `absent` or an exact version.
#
# @example
#   include dockerinstall::runc
class dockerinstall::runc (
  String $package_name = 'runc',
  String $ensure = 'installed',
) {
  package { 'runc':
    ensure => $ensure,
    name   => $package_name,
  }
}

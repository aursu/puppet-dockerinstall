# @summary Podman, the daemonless container engine
#
# Podman runs OCI containers without a daemon. It needs an OCI runtime
# (`dockerinstall::runc`) and pulls `conmon`, `containers-common` and the network stack as
# package dependencies.
#
# Podman and Docker CE do not share a Rocky 8 host: Podman 4.9 requires `runc >= 1.0.0-57`,
# and `containerd.io` from the Docker CE repository conflicts with and obsoletes the OS `runc`
# while its own unversioned `runc` does not satisfy that requirement (checked with dnf on
# Rocky 8.10, 2026-12-24).
#
# @param package_name
#   The OS package to manage.
# @param ensure
#   Package state or version: `installed`, `latest`, `absent` or an exact version.
#
# @example
#   include dockerinstall::podman
class dockerinstall::podman (
  String $package_name = 'podman',
  String $ensure = 'installed',
) {
  package { 'podman':
    ensure => $ensure,
    name   => $package_name,
  }
}

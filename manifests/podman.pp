# @summary Podman, the daemonless container engine
#
# Podman runs OCI containers without a daemon. It needs an OCI runtime
# (`dockerinstall::runc`) and pulls `conmon`, `containers-common` and the network stack as
# package dependencies.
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

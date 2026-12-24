# @summary Podman with Skopeo and runc from the OS repositories
#
# Each component is its own class; set their parameters through Hiera
# (`dockerinstall::podman::ensure`, ...).
#
# @example
#   include dockerinstall::profile::podman
class dockerinstall::profile::podman {
  contain dockerinstall::runc
  contain dockerinstall::podman
  contain dockerinstall::skopeo

  Class['dockerinstall::runc'] -> Class['dockerinstall::podman']
}

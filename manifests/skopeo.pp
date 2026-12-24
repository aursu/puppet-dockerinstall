# @summary Skopeo, the container image and registry tool
#
# Skopeo copies, inspects and signs container images between registries and local storage
# without pulling them into an engine.
#
# @param package_name
#   The OS package to manage.
# @param ensure
#   Package state or version: `installed`, `latest`, `absent` or an exact version.
#
# @example
#   include dockerinstall::skopeo
class dockerinstall::skopeo (
  String $package_name = 'skopeo',
  String $ensure = 'installed',
) {
  package { 'skopeo':
    ensure => $ensure,
    name   => $package_name,
  }
}

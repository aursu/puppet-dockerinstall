# Docker Compose installation
#
# @summary Docker Compose installation
#
# @param manage_binary
#   Install Docker Compose from the standalone binary published on GitHub
#   releases, into `binary_path` (and, for v2+, into the CLI plugin directory).
#
#   **Default `false` — the standalone binary is decomissioned.** Compose ships
#   as the `docker-compose-plugin` package from the same Docker CE repository
#   the daemon comes from, which is what `manage_package` installs and what the
#   `composeplugin` provider of `dockerservice` drives. Setting this to `true`
#   with `manage_package` left on puts two owners on
#   `/usr/libexec/docker/cli-plugins/docker-compose` — the file and the package
#   — so turn `manage_package` off if the download is really wanted.
#
#   With `manage_binary` false the class declares nothing about the binary: it
#   is not removed either. To take a previously downloaded binary off a host,
#   set `manage_binary => true` and `binary_ensure => 'absent'`, which is what
#   `dockerinstall::profile::decomission` does.
#
# @param manage_package
#   Whether to install Compose from the `docker-compose-plugin` package.
#
# @param package_name
#   Name of the Compose plugin package.
#
# @param package_ensure
#   `ensure` for the Compose plugin package.
#
# @param install_plugin
#   Whether to install the downloaded Docker Compose binary as a docker CLI
#   plugin as well. Applies only when `manage_binary` is true, and works only
#   for Docker Compose v2+.
#
# @example
#   include dockerinstall::compose
class dockerinstall::compose (
  String $download_name = $dockerinstall::globals::compose_download_name,
  String $checksum_name = $dockerinstall::globals::compose_checksum_name,
  String $checksum_command = $dockerinstall::params::compose_checksum_command,
  Stdlib::Absolutepath $tmpdir = $dockerinstall::params::download_tmpdir,
  Stdlib::Absolutepath $binary_path = $dockerinstall::params::compose_binary_path,
  Stdlib::Absolutepath $rundir = $dockerinstall::params::compose_rundir,
  Stdlib::Absolutepath $libdir = $dockerinstall::params::compose_libdir,
  String $binary_ensure = 'file',
  Boolean $install_plugin = $dockerinstall::globals::install_plugin,
  Boolean $manage_binary = false,
  Boolean $manage_package = true,
  String $package_name = $dockerinstall::params::compose_package_name,
  String $package_ensure = 'installed',
) inherits dockerinstall::globals {
  $download_version  = $dockerinstall::globals::compose_download_version

  # in URL base folder located Docker Compose binary and checksum
  $download_url_base = $dockerinstall::globals::compose_download_urlbase

  $plugin_path       = $dockerinstall::params::compose_plugin_path

  # we store all checksum files in temporary folder, therefore add suffix to
  # not overwrite
  $checksum_version_name = "${checksum_name}.${download_version}"
  $checksum_download_path = "${tmpdir}/${checksum_version_name}"

  if $manage_package {
    package { 'docker-compose-plugin':
      ensure => $package_ensure,
      name   => $package_name,
    }

    # The plugin comes from the Docker CE repository. Where that repository is
    # managed in the same catalog, it has to be in place first; where Compose
    # comes from elsewhere, this class is used on its own and there is nothing
    # to order against.
    if defined(Class['dockerinstall::repos']) {
      Class['dockerinstall::repos'] -> Package['docker-compose-plugin']
    }
  }

  if $manage_binary {
    if $binary_ensure == 'file' {
      exec {
        default:
          path => '/bin:/usr/bin',
          cwd  => $tmpdir,
          ;
        # download checksm file into temporary directory
        'docker-compose-checksum':
          command => "curl -L ${download_url_base}/${checksum_name} -o ${checksum_version_name}",
          # creates => $checksum_download_path,
          unless  => "grep ${download_name} ${checksum_download_path}",
          ;
        # download binary if checksum not match
        'docker-compose-download':
          command => "curl -L ${download_url_base}/${download_name} -o ${download_name}",
          unless  => "${checksum_command} -c ${checksum_version_name}",
          require => Exec['docker-compose-checksum'],
          notify  => File['docker-compose'],
          ;
      }

      $compose_setup = {
        source => "file://${tmpdir}/${download_name}",
        mode   => '0755',
        owner  => 'root',
        group  => 'root',
      }

      if $install_plugin {
        file { 'docker-compose-plugin':
          ensure  => file,
          source  => "file://${tmpdir}/${download_name}",
          mode    => '0755',
          owner   => 'root',
          group   => 'root',
          path    => $plugin_path,
          require => Exec['docker-compose-download'],
        }
      }
    }
    else {
      $compose_setup = {}
    }

    # install binary into specified location (by default is
    # /usr/local/bin/docker-compose)
    file { 'docker-compose':
      *      => $compose_setup,
      ensure => $binary_ensure,
      path   => $binary_path,
    }
  }

  file { [$rundir, $libdir]:
    ensure => directory,
    mode   => '0755',
    force  => true,
  }
}

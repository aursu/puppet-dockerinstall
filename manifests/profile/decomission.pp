# @summary Docker daemon decomission
#
# Docker daemon decomission
#
# @example
#   include dockerinstall::profile::decomission
class dockerinstall::profile::decomission {
  include dockerinstall

  class { 'dockerinstall::repos':
    repo_ensure => 'absent',
  }

  package {
    'docker-ce-rootless-extras': ;
    'docker-scan-plugin': ;
    default:
      ensure => 'absent',
      before => Class['dockerinstall::install']
      ;
  }

  class { 'dockerinstall::install':
    manage_package       => true,
    manage_cli           => true,
    version              => 'absent',
    containerd_version   => 'absent',
    prerequired_packages => [],
  }
  contain dockerinstall::install

  class { 'dockerinstall::config':
    config_ensure  => 'absent',
    user_ensure    => 'absent',
    group_ensure   => 'absent',
    manage_package => false,
  }
  contain dockerinstall::config

  class { 'dockerinstall::service':
    manage_service        => true,
    service_ensure        => 'stopped',
    service_config_ensure => 'absent',
    service_enable        => false,
    manage_users          => false,
    manage_package        => false,
  }
  contain dockerinstall::service

  # manage_binary is off by default, so removal has to be asked for explicitly:
  # this is the one place that still knows about the standalone binary, and it
  # is what takes a host that had it back off it.
  class { 'dockerinstall::compose':
    manage_binary  => true,
    binary_ensure  => 'absent',
    package_ensure => 'absent',
  }

  Class['dockerinstall::service']
  -> Class['dockerinstall::config']
  -> Class['dockerinstall::install']
}

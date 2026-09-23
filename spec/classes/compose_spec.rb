require 'spec_helper'

describe 'dockerinstall::compose' do
  let(:pre_condition) { 'include dockerinstall' }

  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      it { is_expected.to compile }

      # The standalone binary is decomissioned: Compose comes from the
      # docker-compose-plugin package, and the class only has to make sure the
      # project directory everything else writes under exists.
      it {
        is_expected.to contain_package('docker-compose-plugin')
          .with_ensure('installed')
          .with_name('docker-compose-plugin')
      }

      it { is_expected.to contain_file('/var/lib/compose').with_ensure('directory') }
      it { is_expected.to contain_file('/run/compose').with_ensure('directory') }

      it { is_expected.not_to contain_exec('docker-compose-checksum') }
      it { is_expected.not_to contain_exec('docker-compose-download') }
      it { is_expected.not_to contain_file('docker-compose') }
      it { is_expected.not_to contain_file('docker-compose-plugin') }

      context 'with package management disabled' do
        let(:params) { { manage_package: false } }

        it { is_expected.not_to contain_package('docker-compose-plugin') }
      end

      context 'with manage_binary' do
        let(:params) { { manage_binary: true, manage_package: false } }

        it {
          is_expected.to contain_exec('docker-compose-checksum')
            .with_command(%r{curl -L https://github.com/docker/compose/releases/download/v[25]\.[0-9]+\.[0-9]+/docker-compose-linux-x86_64.sha256 -o docker-compose-linux-x86_64.sha256\.[25]\.[0-9]+\.[0-9]+})
            .with_unless(%r{grep docker-compose-linux-x86_64 /tmp/docker-compose-linux-x86_64.sha256\.[25]\.[0-9]+\.[0-9]+})
        }

        it {
          is_expected.to contain_exec('docker-compose-download')
            .with_command(%r{curl -L https://github.com/docker/compose/releases/download/v[25]\.[0-9]+\.[0-9]+/docker-compose-linux-x86_64 -o docker-compose-linux-x86_64})
            .with_unless(%r{sha256sum -c docker-compose-linux-x86_64.sha256\.[25]\.[0-9]+\.[0-9]+})
        }

        it {
          is_expected.to contain_file('docker-compose-plugin')
            .with_path('/usr/libexec/docker/cli-plugins/docker-compose')
            .with_source('file:///tmp/docker-compose-linux-x86_64')
        }

        it {
          is_expected.to contain_file('docker-compose')
            .with_path('/usr/local/bin/docker-compose')
            .with_ensure('file')
        }

        context 'with binary_ensure absent' do
          let(:params) { super().merge(binary_ensure: 'absent') }

          it { is_expected.to contain_file('docker-compose').with_ensure('absent') }
          it { is_expected.not_to contain_exec('docker-compose-download') }
        end

        context 'with compose version v1' do
          let(:pre_condition) do
            <<-PRECOND
            class { 'dockerinstall': compose_version => '1.29.2' }
            PRECOND
          end

          it {
            is_expected.to contain_exec('docker-compose-checksum')
              .with_command('curl -L https://github.com/docker/compose/releases/download/1.29.2/docker-compose-Linux-x86_64.sha256 -o docker-compose-Linux-x86_64.sha256.1.29.2')
              .with_unless('grep docker-compose-Linux-x86_64 /tmp/docker-compose-Linux-x86_64.sha256.1.29.2')
          }

          it {
            is_expected.to contain_exec('docker-compose-download')
              .with_command('curl -L https://github.com/docker/compose/releases/download/1.29.2/docker-compose-Linux-x86_64 -o docker-compose-Linux-x86_64')
              .with_unless('sha256sum -c docker-compose-Linux-x86_64.sha256.1.29.2')
          }

          it {
            is_expected.not_to contain_file('docker-compose-plugin')
          }
        end
      end
    end
  end
end

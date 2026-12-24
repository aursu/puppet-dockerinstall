require 'spec_helper'

describe 'dockerinstall::podman' do
  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      it { is_expected.to compile.with_all_deps }
      it { is_expected.to contain_package('podman').with_ensure('installed').with_name('podman') }

      context 'with a pinned version and another package name' do
        let(:params) { { package_name: 'podman-custom', ensure: '1.2.3' } }

        it { is_expected.to contain_package('podman').with_ensure('1.2.3').with_name('podman-custom') }
      end
    end
  end
end

require 'spec_helper'

describe 'dockerinstall::profile::podman' do
  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      it { is_expected.to compile.with_all_deps }
      it { is_expected.to contain_class('dockerinstall::runc').that_comes_before('Class[dockerinstall::podman]') }
      it { is_expected.to contain_class('dockerinstall::podman') }
      it { is_expected.to contain_class('dockerinstall::skopeo') }
      it { is_expected.to contain_package('podman') }
      it { is_expected.to contain_package('skopeo') }
      it { is_expected.to contain_package('runc') }
    end
  end
end

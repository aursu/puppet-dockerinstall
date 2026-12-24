require 'spec_helper'

describe 'dockerinstall::skopeo' do
  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      it { is_expected.to compile.with_all_deps }
      it { is_expected.to contain_package('skopeo').with_ensure('installed').with_name('skopeo') }

      context 'with a pinned version and another package name' do
        let(:params) { { package_name: 'skopeo-custom', ensure: '1.2.3' } }

        it { is_expected.to contain_package('skopeo').with_ensure('1.2.3').with_name('skopeo-custom') }
      end
    end
  end
end

import os

import testinfra.utils.ansible_runner

testinfra_hosts = testinfra.utils.ansible_runner.AnsibleRunner(
    os.environ['MOLECULE_INVENTORY_FILE']).get_hosts('all')


def test_hosts_file(host):
    f = host.file('/etc/hosts')

    assert f.exists
    assert f.user == 'root'
    assert f.group == 'root'


def test_rkhunter_package_installed(host):
    pkg = host.package('rkhunter')

    assert pkg.is_installed


def test_rkhunter_binary_present(host):
    f = host.file('/usr/bin/rkhunter')

    assert f.exists
    assert f.is_file


def test_rkhunter_config_present(host):
    f = host.file('/etc/rkhunter.conf')

    assert f.exists
    assert f.is_file

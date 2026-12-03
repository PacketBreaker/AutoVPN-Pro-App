// AutoVPN-Pro smoke test: pre-configured servers ship correctly.
import 'package:flutter_test/flutter_test.dart';
import 'package:autovpn_pro/theme.dart';

void main() {
  test('AutoVPN-Pro ships three pre-configured tunnels', () {
    final configs = AutoVpnDefaults.defaultConfigs();
    expect(configs.length, 3);
    expect(configs[0].tunnelDomain, AutoVpnDefaults.slipstreamDomain);
    expect(configs[0].isSlipstream, isTrue);
    expect(configs[1].tunnelDomain, AutoVpnDefaults.dnsBoostDomain);
    expect(configs[1].publicKey, AutoVpnDefaults.dnsBoostPublicKey);
    expect(configs[2].tunnelDomain, AutoVpnDefaults.slowDnsDomain);
    expect(configs[2].publicKey, AutoVpnDefaults.slowDnsPublicKey);
  });

  test('AutoVPN-Pro ships three default DNS resolvers', () {
    final servers = AutoVpnDefaults.defaultDnsServers();
    expect(servers.length, 3);
    expect(servers.map((s) => s.address),
        containsAll(['8.8.8.8', '1.1.1.1', '9.9.9.9']));
  });

  test('Brand colors are the violet-magenta theme', () {
    expect(AutoVpnTheme.violet.toARGB32(), 0xFF7C3AED);
    expect(AutoVpnTheme.magenta.toARGB32(), 0xFFD946EF);
    expect(AutoVpnTheme.background.toARGB32(), 0xFF0F172A);
  });
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'services/storage_service.dart';
import 'screens/home_screen.dart';
import 'theme.dart';
import 'models/dns_server.dart';
import 'models/dnstt_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await StorageService.init();
  final appState = AppState();
  await appState.init(storage);

  // Seed AutoVPN-Pro defaults on first run (only when nothing is stored).
  if (appState.dnsServers.isEmpty) {
    final defaultDns = AutoVpnDefaults.defaultDnsServers();
    for (final dns in defaultDns) {
      await appState.addDnsServer(dns);
    }
    // Look up the stored instance by address (stored ids come from storage).
    final googleDns = appState.dnsServers.firstWhere(
      (s) => s.address == '8.8.8.8',
      orElse: () => appState.dnsServers.first,
    );
    await appState.setActiveDns(googleDns);
    await appState.setUseAutoDns(true);
  }

  if (appState.dnsttConfigs.isEmpty) {
    final defaults = AutoVpnDefaults.defaultConfigs();
    for (final config in defaults) {
      await appState.addDnsttConfig(config);
    }
    // Default protocol: Slipstream (fastest) — look up the stored instance.
    final slipstream = appState.dnsttConfigs.firstWhere(
      (c) => c.isSlipstream,
      orElse: () => appState.dnsttConfigs.first,
    );
    await appState.setActiveConfig(slipstream);
  }

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const AutoVpnProApp(),
    ),
  );
}

class AutoVpnProApp extends StatelessWidget {
  const AutoVpnProApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AutoVpnTheme.dark();
    return MaterialApp(
      title: 'AutoVPN-Pro',
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: theme,
      themeMode: ThemeMode.dark,
      home: const HomeScreen(),
    );
  }
}

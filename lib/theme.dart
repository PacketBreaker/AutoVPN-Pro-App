import 'package:flutter/material.dart';
import 'models/dns_server.dart';
import 'models/dnstt_config.dart';

/// AutoVPN-Pro brand colors (violet-magenta on dark slate).
class AutoVpnTheme {
  static const Color violet = Color(0xFF7C3AED);
  static const Color magenta = Color(0xFFD946EF);
  static const Color background = Color(0xFF0F172A);
  static const Color surface = Color(0xFF1E293B);
  static const Color surfaceLight = Color(0xFF334155);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      primary: violet,
      secondary: magenta,
      surface: surface,
      onPrimary: Colors.white,
      onSurface: textPrimary,
    );
    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: surfaceLight, width: 1),
        ),
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: surfaceLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: surfaceLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: violet, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        hintStyle: const TextStyle(color: textMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: violet,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: surfaceLight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: violet,
        foregroundColor: Colors.white,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: magenta,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: surfaceLight,
        contentTextStyle: TextStyle(color: textPrimary),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? Colors.white : textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? violet : surfaceLight,
        ),
      ),
    );
  }
}

/// AutoVPN-Pro pre-configured tunnel servers (abdelrahmanserver.tech).
/// Shipped as defaults on first run; fully editable/deletable in Configs.
class AutoVpnDefaults {
  static const String slipstreamDomain = 'slip.abdelrahmanserver.tech';
  static const String dnsBoostDomain = 'v2dns.abdelrahmanserver.tech';
  static const String dnsBoostPublicKey =
      '1a7de660b1a0879089734e140bfaac24a76f9ce5bb1ebdc1fa666e1c23eb5c7a';
  static const String slowDnsDomain = 'dns.abdelrahmanserver.tech';
  static const String slowDnsPublicKey =
      '31d129f1a5da959091070178b783ab509e0cc65b40271d2be90975a4e6be1007';

  static List<DnsttConfig> defaultConfigs() => [
        DnsttConfig(
          name: 'AutoVPN-Pro Slipstream',
          publicKey: '',
          tunnelDomain: slipstreamDomain,
          transportType: TransportType.slipstream,
          tunnelType: TunnelType.socks5,
          congestionControl: 'dcubic',
          keepAliveInterval: 400,
        ),
        DnsttConfig(
          name: 'AutoVPN-Pro DNS Boost',
          publicKey: dnsBoostPublicKey,
          tunnelDomain: dnsBoostDomain,
          transportType: TransportType.dnstt,
          tunnelType: TunnelType.socks5,
        ),
        DnsttConfig(
          name: 'AutoVPN-Pro SlowDNS',
          publicKey: slowDnsPublicKey,
          tunnelDomain: slowDnsDomain,
          transportType: TransportType.dnstt,
          tunnelType: TunnelType.ssh,
        ),
      ];

  static List<DnsServer> defaultDnsServers() => [
        DnsServer(name: 'Google DNS', address: '8.8.8.8'),
        DnsServer(name: 'Cloudflare DNS', address: '1.1.1.1'),
        DnsServer(name: 'Quad9 DNS', address: '9.9.9.9'),
      ];
}


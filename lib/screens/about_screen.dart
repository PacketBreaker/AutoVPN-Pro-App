import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import '../theme.dart';

/// About / Credits screen — the developer credit is the centerpiece here,
/// designed like a professional product's credits page.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _openTelegram(BuildContext context) async {
    final appUrl = Uri.parse('tg://resolve?domain=PacketBreaker');
    final webUrl = Uri.parse('https://t.me/PacketBreaker');
    if (await canLaunchUrl(appUrl)) {
      await launchUrl(appUrl);
    } else if (await canLaunchUrl(webUrl)) {
      await launchUrl(webUrl, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Telegram')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---- App identity ----
            Column(
              children: [
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: AutoVpnTheme.violet.withOpacity(0.45),
                        blurRadius: 24,
                        spreadRadius: 2,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Image.asset(
                      'assets/icon.png',
                      width: 104,
                      height: 104,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: AutoVpnTheme.violet,
                        child: const Icon(
                          Icons.shield_outlined,
                          size: 56,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'AutoVPN-Pro',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                const Text(
                  'DNS Tunnel VPN',
                  style: TextStyle(
                    fontSize: 15,
                    color: AutoVpnTheme.textMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AutoVpnTheme.violet.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AutoVpnTheme.violet.withOpacity(0.4),
                    ),
                  ),
                  child: const Text(
                    'Version 1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AutoVpnTheme.magenta,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // ---- Developer credit (the centerpiece) ----
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF7C3AED),
                    Color(0xFFD946EF),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AutoVpnTheme.violet.withOpacity(0.35),
                    blurRadius: 20,
                    spreadRadius: 1,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(1.5),
                child: Container(
                  decoration: BoxDecoration(
                    color: AutoVpnTheme.surface,
                    borderRadius: BorderRadius.circular(19),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'C R E A T E D   B Y',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3,
                          color: AutoVpnTheme.magenta,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Eng. Abdelrahman Rabie',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        height: 2,
                        width: 64,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          gradient: const LinearGradient(
                            colors: [
                              AutoVpnTheme.violet,
                              AutoVpnTheme.magenta,
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Copyright (c) 2026 Eng. Abdelrahman Rabie.\nAll rights reserved.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AutoVpnTheme.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _openTelegram(context),
                          icon: const Icon(Icons.send, size: 18),
                          label: const Text(
                            'Telegram: @PacketBreaker',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                              color: AutoVpnTheme.magenta,
                              width: 1.5,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ---- Server ----
            _buildSectionCard(
              context,
              icon: Icons.dns,
              title: 'Server',
              children: const [
                _AboutRow(label: 'Server', value: 'abdelrahmanserver.tech'),
                SizedBox(height: 8),
                _AboutRow(
                  label: 'Protocols',
                  value: 'Slipstream, DNSTT',
                ),
                SizedBox(height: 8),
                _AboutRow(
                  label: 'Tunnels',
                  value: 'Slipstream (V2Ray) · DNS Boost (V2Ray) · SlowDNS (SSH)',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ---- Open source attribution ----
            _buildSectionCard(
              context,
              icon: Icons.code,
              title: 'Open Source',
              children: const [
                Text(
                  'AutoVPN-Pro is built on the open-source DNSTT Client by dnstt-xyz, the dnstt protocol (Bam Software, CC0) and Slipstream (Mygod). License notices are included with the app.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.6,
                    color: AutoVpnTheme.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'AutoVPN-Pro  ·  abdelrahmanserver.tech',
              style: TextStyle(
                fontSize: 12,
                color: AutoVpnTheme.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: AutoVpnTheme.magenta),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  final String label;
  final String value;

  const _AboutRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 78,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AutoVpnTheme.textMuted,
            ),
          ),
        ),
        Expanded(
          child: SelectableText(
            value,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }
}

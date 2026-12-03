import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';
import '../providers/app_state.dart';
import '../services/vpn_service.dart';
import '../models/dnstt_config.dart';
import 'dns_management_screen.dart';
import 'config_management_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

enum ConnectionMode { vpn, proxy }

class _HomeScreenState extends State<HomeScreen> {
  final VpnService _vpnService = VpnService();
  ConnectionMode _connectionMode = ConnectionMode.vpn;

  @override
  void initState() {
    super.initState();
    _vpnService.init();

    // Restore saved connection mode
    final appState = Provider.of<AppState>(context, listen: false);
    _connectionMode = appState.connectionMode == 'proxy'
        ? ConnectionMode.proxy
        : ConnectionMode.vpn;

    // Listen to VPN state changes and update app state accordingly
    _vpnService.stateStream.listen((vpnState) {
      final appState = Provider.of<AppState>(context, listen: false);
      switch (vpnState) {
        case VpnState.connecting:
          appState.setConnectionStatus(ConnectionStatus.connecting);
          break;
        case VpnState.connected:
          appState.setConnectionStatus(ConnectionStatus.connected);
          break;
        case VpnState.disconnected:
        case VpnState.disconnecting:
          appState.setConnectionStatus(ConnectionStatus.disconnected);
          break;
        case VpnState.error:
          appState.setConnectionStatus(ConnectionStatus.error, 'VPN connection failed');
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  colors: [AutoVpnTheme.violet, AutoVpnTheme.magenta],
                ),
              ),
              child: const Icon(Icons.shield_outlined, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Text(
              'AutoVPN-Pro',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildVpnConnectionCard(context, state),
                const SizedBox(height: 16),
                _buildMenuCards(context, state),
                const SizedBox(height: 20),
                _buildCreditFooter(context),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Visible, readable credit footer — violet-magenta brand, not faded out.
  Widget _buildCreditFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AutoVpnTheme.violet.withOpacity(0.45),
          width: 1,
        ),
        gradient: LinearGradient(
          colors: [
            AutoVpnTheme.violet.withOpacity(0.14),
            AutoVpnTheme.magenta.withOpacity(0.10),
          ],
        ),
      ),
      child: Column(
        children: [
          const Text(
            'Eng. Abdelrahman Rabie',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AutoVpnTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            'Copyright (c) 2026 Eng. Abdelrahman Rabie. All rights reserved.',
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: AutoVpnTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () async {
              final appUrl = Uri.parse('tg://resolve?domain=PacketBreaker');
              final webUrl = Uri.parse('https://t.me/PacketBreaker');
              if (await canLaunchUrl(appUrl)) {
                await launchUrl(appUrl);
              } else if (await canLaunchUrl(webUrl)) {
                await launchUrl(webUrl, mode: LaunchMode.externalApplication);
              }
            },
            child: const Text(
              'Telegram: @PacketBreaker',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AutoVpnTheme.magenta,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProxyNotice(BuildContext context, AppState state) {
    final isSshTunnel = _vpnService.isSshTunnelMode;
    final proxyAddress = _vpnService.socksProxyAddress;
    final proxyPort = state.proxyPort;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AutoVpnTheme.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AutoVpnTheme.success.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, size: 20, color: AutoVpnTheme.success),
              const SizedBox(width: 8),
              Text(
                isSshTunnel ? 'SSH Tunnel Active' : 'SOCKS5 Proxy Active',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AutoVpnTheme.success,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Local Proxy Address:',
            style: TextStyle(fontSize: 12, color: AutoVpnTheme.textMuted),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AutoVpnTheme.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AutoVpnTheme.success.withOpacity(0.4)),
                  ),
                  child: SelectableText(
                    proxyAddress,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: AutoVpnTheme.success,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: proxyAddress));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Address copied!'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Icon(Icons.copy, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                final telegramUrl = Uri.parse(
                  'tg://socks?server=127.0.0.1&port=$proxyPort',
                );
                if (await canLaunchUrl(telegramUrl)) {
                  await launchUrl(telegramUrl);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Telegram is not installed or cannot open the link'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.send, size: 18),
              label: const Text('Add Proxy to Telegram'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0088CC),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVpnConnectionCard(BuildContext context, AppState state) {
    final isConnected = state.connectionStatus == ConnectionStatus.connected;
    final isConnecting = state.connectionStatus == ConnectionStatus.connecting;
    final isDisconnected = state.connectionStatus == ConnectionStatus.disconnected;
    final isError = state.connectionStatus == ConnectionStatus.error;
    final canConnect = state.activeConfig != null && state.activeDns != null;

    final statusColor = switch (state.connectionStatus) {
      ConnectionStatus.connected => AutoVpnTheme.success,
      ConnectionStatus.connecting => AutoVpnTheme.warning,
      ConnectionStatus.error => AutoVpnTheme.error,
      ConnectionStatus.disconnected => AutoVpnTheme.textMuted,
    };

    final statusText = switch (state.connectionStatus) {
      ConnectionStatus.connected => 'Connected',
      ConnectionStatus.connecting => 'Connecting...',
      ConnectionStatus.error => 'Error',
      ConnectionStatus.disconnected => 'Disconnected',
    };

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Large connect button — violet-magenta gradient, green when connected
            GestureDetector(
              onTap: () {
                if (isConnecting) {
                  _cancelConnection(context, state);
                } else if (isConnected) {
                  _disconnect(context, state);
                } else if (canConnect && (isDisconnected || isError)) {
                  _connect(context, state);
                }
              },
              child: Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isConnected
                      ? const LinearGradient(
                          colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : isConnecting
                          ? const LinearGradient(
                              colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : isError
                              ? const LinearGradient(
                                  colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : canConnect
                                  ? const LinearGradient(
                                      colors: [
                                        AutoVpnTheme.violet,
                                        AutoVpnTheme.magenta,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                                  : null,
                  color: canConnect || isConnected || isConnecting || isError
                      ? null
                      : AutoVpnTheme.surfaceLight,
                  boxShadow: [
                    BoxShadow(
                      color: (isConnected
                              ? AutoVpnTheme.success
                              : isConnecting
                                  ? AutoVpnTheme.warning
                                  : isError
                                      ? AutoVpnTheme.error
                                      : AutoVpnTheme.violet)
                          .withOpacity(0.45),
                      blurRadius: 28,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Center(
                  child: isConnecting
                      ? const Icon(Icons.close, size: 64, color: Colors.white)
                      : Icon(
                          isError
                              ? Icons.refresh
                              : Icons.power_settings_new,
                          size: 64,
                          color: (isConnected || canConnect || isError)
                              ? Colors.white
                              : AutoVpnTheme.textMuted,
                        ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Status pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: statusColor.withOpacity(0.45)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    statusText,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),

            if (isConnecting) ...[
              const SizedBox(height: 6),
              const Text(
                'Tap to cancel',
                style: TextStyle(color: AutoVpnTheme.textMuted, fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ],

            if (state.connectionError != null) ...[
              const SizedBox(height: 8),
              Text(
                state.connectionError!,
                style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
                textAlign: TextAlign.center,
              ),
              if (isError && canConnect) ...[
                const SizedBox(height: 4),
                const Text(
                  'Tap to retry',
                  style: TextStyle(color: AutoVpnTheme.textMuted, fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ],
            ],

            const SizedBox(height: 20),
            const Divider(color: AutoVpnTheme.surfaceLight),
            const SizedBox(height: 12),

            // Config info
            if (state.activeConfig != null) ...[
              _buildInfoItem(
                context,
                Icons.settings,
                'Config',
                state.activeConfig!.name,
              ),
              const SizedBox(height: 8),
              _buildInfoItem(
                context,
                Icons.language,
                'Domain',
                state.activeConfig!.tunnelDomain,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    state.activeConfig!.tunnelType == TunnelType.ssh
                        ? Icons.terminal
                        : Icons.lan,
                    size: 20,
                    color: AutoVpnTheme.textMuted,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Type: ',
                    style: TextStyle(color: AutoVpnTheme.textMuted, fontSize: 14),
                  ),
                  _buildChip(
                    state.activeConfig!.tunnelType == TunnelType.ssh ? 'SSH' : 'SOCKS',
                    state.activeConfig!.tunnelType == TunnelType.ssh
                        ? AutoVpnTheme.violet
                        : AutoVpnTheme.magenta,
                  ),
                  const SizedBox(width: 8),
                  _buildChip(
                    state.activeConfig!.isSlipstream ? 'Slipstream' : 'DNSTT',
                    state.activeConfig!.isSlipstream
                        ? AutoVpnTheme.magenta
                        : AutoVpnTheme.success,
                  ),
                ],
              ),
            ] else
              _buildInfoItem(
                context,
                Icons.settings,
                'Config',
                'No config selected',
                isPlaceholder: true,
              ),

            const SizedBox(height: 8),

            // DNS info
            if (state.activeDns != null)
              _buildInfoItem(
                context,
                Icons.dns,
                'DNS',
                state.useAutoDns
                    ? '${state.activeDns!.address} (Auto)'
                    : state.activeDns!.address,
              )
            else
              _buildInfoItem(
                context,
                Icons.dns,
                'DNS',
                'No DNS selected',
                isPlaceholder: true,
              ),

            if (!canConnect && isDisconnected) ...[
              const SizedBox(height: 16),
              const Text(
                'Select a config and DNS server to connect',
                style: TextStyle(color: AutoVpnTheme.textMuted, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],

            // Mode toggle for Android (VPN or Proxy)
            if (Platform.isAndroid && isDisconnected && canConnect) ...[
              const SizedBox(height: 16),
              _buildModeToggle(context),
            ],

            // Show proxy notice when connected in proxy mode (desktop or Android proxy mode)
            if (isConnected &&
                (VpnService.isDesktopPlatform ||
                    _vpnService.isProxyMode ||
                    (_vpnService.isSshTunnelMode &&
                        _connectionMode == ConnectionMode.proxy))) ...[
              const SizedBox(height: 16),
              const Divider(color: AutoVpnTheme.surfaceLight),
              const SizedBox(height: 12),
              _buildProxyNotice(context, state),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildModeToggle(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AutoVpnTheme.surfaceLight.withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildModeButton(
            context,
            icon: Icons.vpn_key,
            label: 'VPN Mode',
            isSelected: _connectionMode == ConnectionMode.vpn,
            onTap: () {
              setState(() => _connectionMode = ConnectionMode.vpn);
              Provider.of<AppState>(context, listen: false).setConnectionMode('vpn');
            },
          ),
          const SizedBox(width: 4),
          _buildModeButton(
            context,
            icon: Icons.lan,
            label: 'Proxy Mode',
            isSelected: _connectionMode == ConnectionMode.proxy,
            onTap: () {
              setState(() => _connectionMode = ConnectionMode.proxy);
              Provider.of<AppState>(context, listen: false).setConnectionMode('proxy');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildModeButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? AutoVpnTheme.violet : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : AutoVpnTheme.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : AutoVpnTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    bool isPlaceholder = false,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AutoVpnTheme.textMuted),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(color: AutoVpnTheme.textMuted, fontSize: 14),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontWeight: isPlaceholder ? FontWeight.normal : FontWeight.w500,
              fontSize: 14,
              color: isPlaceholder ? AutoVpnTheme.textMuted : null,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuCards(BuildContext context, AppState state) {
    return Column(
      children: [
        _buildMenuCard(
          context,
          icon: Icons.settings,
          title: 'Configs',
          subtitle: '${state.dnsttConfigs.length} configurations',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ConfigManagementScreen()),
          ),
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          context,
          icon: Icons.dns,
          title: 'DNS Servers',
          subtitle: state.useAutoDns
              ? 'Local DNS: ${state.activeDns?.address ?? 'detecting...'}'
              : '${state.dnsServers.length} servers',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DnsManagementScreen()),
          ),
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          context,
          icon: Icons.tune,
          title: 'Settings',
          subtitle: state.useAutoDns
              ? 'Local DNS on | Port: ${state.proxyPort}'
              : 'Proxy port: ${state.proxyPort}',
          onTap: () => _showSettingsDialog(context, state),
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          context,
          icon: Icons.info_outline,
          title: 'About',
          subtitle: 'Eng. Abdelrahman Rabie  ·  @PacketBreaker',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AboutScreen()),
          ),
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          context,
          icon: Icons.send,
          title: 'Telegram',
          subtitle: '@PacketBreaker',
          onTap: () async {
            final appUrl = Uri.parse('tg://resolve?domain=PacketBreaker');
            final webUrl = Uri.parse('https://t.me/PacketBreaker');
            if (await canLaunchUrl(appUrl)) {
              await launchUrl(appUrl);
            } else if (await canLaunchUrl(webUrl)) {
              await launchUrl(webUrl, mode: LaunchMode.externalApplication);
            }
          },
        ),
      ],
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Color? color,
  }) {
    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: (color ?? AutoVpnTheme.violet).withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 24, color: color ?? AutoVpnTheme.magenta),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AutoVpnTheme.textMuted),
        ),
        trailing: const Icon(Icons.chevron_right, color: AutoVpnTheme.textMuted),
        onTap: onTap,
        enabled: onTap != null,
      ),
    );
  }

  void _showSettingsDialog(BuildContext context, AppState state) {
    final TextEditingController portController = TextEditingController(
      text: state.proxyPort.toString(),
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Settings'),
        content: StatefulBuilder(
          builder: (stfContext, setDialogState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Local Proxy Port',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: portController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: '1080',
                  helperText: 'Port for local SOCKS5 proxy (1-65535)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Note: Change takes effect on next connection.',
                style: TextStyle(fontSize: 12, color: AutoVpnTheme.textMuted),
              ),
              const Divider(color: AutoVpnTheme.surfaceLight),
              const SizedBox(height: 8),
              const Text(
                'DNS Detection',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Use Local DNS (Beta)'),
                subtitle: state.useAutoDns
                    ? Text(
                        state.activeDns != null
                            ? 'Detected: ${state.activeDns!.address}'
                            : state.autoDnsError ?? 'Detecting...',
                        style: TextStyle(
                          fontSize: 12,
                          color: state.activeDns != null
                              ? AutoVpnTheme.success
                              : AutoVpnTheme.warning,
                        ),
                      )
                    : const Text(
                        'Use system DNS from active network',
                        style: TextStyle(fontSize: 12),
                      ),
                value: state.useAutoDns,
                onChanged: (value) async {
                  await state.setUseAutoDns(value);
                  setDialogState(() {});
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final portText = portController.text.trim();
              final port = int.tryParse(portText);
              if (port != null && port >= 1 && port <= 65535) {
                state.setProxyPort(port);
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Proxy port set to $port'),
                    backgroundColor: AutoVpnTheme.success,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a valid port (1-65535)'),
                    backgroundColor: AutoVpnTheme.error,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _connect(BuildContext context, AppState state) async {
    if (state.useAutoDns) {
      await state.refreshAutoDns();
      if (state.activeDns == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.autoDnsError ?? 'Could not detect system DNS'),
              backgroundColor: AutoVpnTheme.error,
            ),
          );
        }
        return;
      }
    }

    final isDesktop = VpnService.isDesktopPlatform;
    final isSshTunnel = state.activeConfig?.tunnelType == TunnelType.ssh;
    final isSlipstream = state.activeConfig?.isSlipstream ?? false;
    final useProxyMode =
        isDesktop || (Platform.isAndroid && _connectionMode == ConnectionMode.proxy);

    // Determine connection type for permission and messages
    String connectionType;
    final protocolName = isSlipstream ? 'Slipstream' : 'DNSTT';
    if (isSshTunnel) {
      connectionType = useProxyMode ? 'SSH tunnel (proxy)' : 'SSH tunnel (VPN)';
    } else {
      connectionType = useProxyMode ? '$protocolName proxy' : '$protocolName VPN';
    }

    // Validate SSH settings if SSH tunnel type
    if (isSshTunnel) {
      final config = state.activeConfig!;
      if (config.sshUsername == null || config.sshUsername!.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('SSH username is required. Please configure in settings.'),
              backgroundColor: AutoVpnTheme.error,
            ),
          );
        }
        return;
      }
      if ((config.sshPassword == null || config.sshPassword!.isEmpty) &&
          (config.sshPrivateKey == null || config.sshPrivateKey!.isEmpty)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('SSH password or private key is required.'),
              backgroundColor: AutoVpnTheme.error,
            ),
          );
        }
        return;
      }
    }

    // Request VPN permission first (no-op on desktop and proxy mode)
    final needsVpnPermission = !isDesktop && !useProxyMode;
    if (needsVpnPermission) {
      final permissionGranted = await _vpnService.requestPermission();
      if (!permissionGranted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$connectionType permission denied'),
              backgroundColor: AutoVpnTheme.error,
            ),
          );
        }
        return;
      }
    }

    // Set the proxy port on VpnService for display purposes
    _vpnService.proxyPort = state.proxyPort;

    bool success;

    if (isSshTunnel && useProxyMode) {
      // SSH tunnel in proxy mode - DNSTT + SSH, no VPN
      final config = state.activeConfig!;
      success = await _vpnService.connectSshTunnel(
        dnsServer: state.activeDns?.address ?? '8.8.8.8',
        tunnelDomain: config.tunnelDomain,
        publicKey: config.publicKey,
        sshUsername: config.sshUsername!,
        sshPassword: config.sshPassword,
        sshPrivateKey: config.sshPrivateKey,
      );
    } else if (isSshTunnel && !useProxyMode) {
      // SSH tunnel in VPN mode - DNSTT + SSH + VPN routing
      final config = state.activeConfig!;
      success = await _vpnService.connectSshTunnelVpn(
        dnsServer: state.activeDns?.address ?? '8.8.8.8',
        tunnelDomain: config.tunnelDomain,
        publicKey: config.publicKey,
        sshUsername: config.sshUsername!,
        sshPassword: config.sshPassword,
        sshPrivateKey: config.sshPrivateKey,
      );
    } else if (isSlipstream && useProxyMode) {
      // Slipstream in proxy mode
      final config = state.activeConfig!;
      success = await _vpnService.connectSlipstreamProxy(
        dnsServer: state.activeDns?.address ?? '8.8.8.8',
        tunnelDomain: config.tunnelDomain,
        proxyPort: state.proxyPort,
        congestionControl: config.congestionControl ?? 'dcubic',
        keepAliveInterval: config.keepAliveInterval ?? 400,
        gso: config.gsoEnabled ?? false,
      );
    } else if (isSlipstream && !useProxyMode) {
      // Slipstream in VPN mode (Android)
      final config = state.activeConfig!;
      success = await _vpnService.connectSlipstream(
        dnsServer: state.activeDns?.address ?? '8.8.8.8',
        tunnelDomain: config.tunnelDomain,
        congestionControl: config.congestionControl ?? 'dcubic',
        keepAliveInterval: config.keepAliveInterval ?? 400,
        gso: config.gsoEnabled ?? false,
      );
    } else if (useProxyMode) {
      // Proxy-only mode (desktop or Android proxy mode)
      success = await _vpnService.connectProxy(
        dnsServer: state.activeDns?.address ?? '8.8.8.8',
        tunnelDomain: state.activeConfig?.tunnelDomain,
        publicKey: state.activeConfig?.publicKey,
        proxyPort: state.proxyPort,
      );
    } else {
      // VPN mode (Android)
      success = await _vpnService.connect(
        proxyHost: '127.0.0.1',
        proxyPort: state.proxyPort,
        dnsServer: state.activeDns?.address ?? '8.8.8.8',
        tunnelDomain: state.activeConfig?.tunnelDomain,
        publicKey: state.activeConfig?.publicKey,
      );
    }

    if (context.mounted) {
      if (success) {
        String successMessage;
        if (isSshTunnel && useProxyMode) {
          successMessage =
              'SSH tunnel (proxy) started on ${_vpnService.socksProxyAddress}';
        } else if (isSshTunnel && !useProxyMode) {
          successMessage = 'SSH tunnel (VPN) connected';
        } else if (useProxyMode || isDesktop) {
          successMessage = '$protocolName proxy started on ${_vpnService.socksProxyAddress}';
        } else {
          successMessage = '$protocolName VPN connected';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage),
            backgroundColor: AutoVpnTheme.success,
          ),
        );
      } else {
        final error = _vpnService.lastError;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error != null
                ? 'Failed to start $connectionType: $error'
                : 'Failed to start $connectionType'),
            backgroundColor: AutoVpnTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _disconnect(BuildContext context, AppState state) async {
    final isDesktop = VpnService.isDesktopPlatform;
    final wasProxyMode = _vpnService.isProxyMode;
    final wasSshTunnelMode = _vpnService.isSshTunnelMode;

    if (wasSshTunnelMode && !isDesktop) {
      await _vpnService.disconnectSshTunnel();
    } else if (wasProxyMode && !isDesktop) {
      await _vpnService.disconnectProxy();
    } else {
      await _vpnService.disconnect();
    }

    if (context.mounted) {
      String disconnectMessage;
      if (wasSshTunnelMode) {
        disconnectMessage = 'SSH tunnel stopped';
      } else if (isDesktop || wasProxyMode) {
        disconnectMessage = 'SOCKS proxy stopped';
      } else {
        disconnectMessage = 'VPN disconnected';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(disconnectMessage)),
      );
    }
  }

  Future<void> _cancelConnection(BuildContext context, AppState state) async {
    if (_vpnService.isSshTunnelMode && !VpnService.isDesktopPlatform) {
      await _vpnService.disconnectSshTunnel();
    } else if (_vpnService.isProxyMode && !VpnService.isDesktopPlatform) {
      await _vpnService.disconnectProxy();
    } else {
      await _vpnService.disconnect();
    }
    state.setConnectionStatus(ConnectionStatus.disconnected);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connection cancelled')),
      );
    }
  }
}

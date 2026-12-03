# AutoVPN-Pro

AutoVPN-Pro is a DNS tunnel VPN app for Android, built on the open-source
DNSTT Client. It tunnels traffic through DNS, supporting two protocols:

- **Slipstream** — QUIC-over-DNS tunnel (~5x faster than DNSTT)
- **DNSTT** — DNS-encoded tunnel using KCP + Noise encryption

Copyright (c) 2026 Eng. Abdelrahman Rabie. All rights reserved.
Telegram: @PacketBreaker

## Features

- DNS tunneling for bypassing network restrictions
- Two tunnel protocols: Slipstream and DNSTT
- Simple one-tap connection
- Multiple DNS server support with latency testing
- Configuration management for both protocols
- **Android**: Full device VPN tunneling or local SOCKS5 proxy
- Pre-configured for abdelrahmanserver.tech (Slipstream, DNS Boost, SlowDNS)

## How It Works

### Slipstream
QUIC-over-DNS for higher throughput with TLS 1.3 encryption:

```
App Traffic → slipstream-client (QUIC) → DNS queries → Server
```

### DNSTT
Data encoded in DNS TXT queries with KCP reliable transport and Noise encryption:

```
App Traffic → SOCKS5 → dnstt tunnel (KCP+Noise) → DNS queries → Server
```

## Usage

### Android
The app creates a system-wide VPN that tunnels all device traffic through DNS.

### Pre-configured servers
On first run the app ships with AutoVPN-Pro servers ready to use:

| Config | Protocol | Domain |
|--------|----------|--------|
| AutoVPN-Pro Slipstream | Slipstream | slip.abdelrahmanserver.tech |
| AutoVPN-Pro DNS Boost | DNSTT | v2dns.abdelrahmanserver.tech |
| AutoVPN-Pro SlowDNS | DNSTT + SSH | dns.abdelrahmanserver.tech |

All configs are editable in the app (Configs screen). The Slipstream server
requires the `slip.` NS record on the server side; DNSTT works now.

## Building from Source

### Prerequisites

- Flutter SDK 3.x+
- Android SDK (API 21+) with NDK
- Go 1.21+
- gomobile: `go install golang.org/x/mobile/cmd/gomobile@latest`
- Java JDK 17
- Rust toolchain (for Slipstream): [https://rustup.rs](https://rustup.rs)
- cargo-ndk (for Android Slipstream): `cargo install cargo-ndk`

### Build Android

```bash
# Clone the repository (with submodules for Slipstream source)
git clone --recursive https://github.com/dnstt-xyz/dnstt_xyz_app.git
cd dnstt_xyz_app

# Install Flutter dependencies
flutter pub get

# Build split APKs (recommended)
flutter build apk --release --split-per-abi
```

### Rebuilding the Go Library

The Go dnstt library source is included in `go_src/`. To rebuild:

```bash
# For Android
cd go_src
gomobile bind -v -androidapi 21 -target=android -o dnstt.aar ./mobile
cp dnstt.aar ../android/app/libs/
```

### Building Slipstream for Android

```bash
# Cross-compile for all Android architectures
./scripts/build_slipstream_android.sh
```

## Project Structure

```
autovpn-app/
├── android/          # Android native code (Kotlin)
├── go_src/           # Go dnstt library source
├── vendor/
│   └── slipstream-rust/  # Slipstream source (git submodule)
├── lib/              # Flutter/Dart code
│   ├── screens/      # UI screens
│   ├── providers/    # State management
│   ├── services/     # VPN, storage, and tunnel services
│   └── models/       # Data models
├── macos/            # macOS platform
├── windows/          # Windows platform
├── linux/            # Linux platform
└── scripts/          # Build scripts (DNSTT + Slipstream)
```

## Server Setup

You need a running tunnel server before using this app. AutoVPN-Pro servers
run on abdelrahmanserver.tech (see the AutoVPN-Pro script).

## License

This project is based on the DNSTT Client by dnstt-xyz and uses the dnstt
protocol. See [go_src/COPYING](go_src/COPYING) for the dnstt license (CC0).
Slipstream is by Mygod. AutoVPN-Pro branding, theme and pre-configuration
are Copyright (c) 2026 Eng. Abdelrahman Rabie. All rights reserved.

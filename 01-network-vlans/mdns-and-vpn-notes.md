# mDNS Reflector, Local Split-DNS & WireGuard Split-Tunnel Notes (Chapter 3)

## 1. mDNS Reflector Scope (Avahi / UniFi / OPNsense)

- **Enable mDNS Repeater / Reflector ONLY on:**
  - `VLAN 10 (Trusted)` <-> `VLAN 20 (IoT & Voice)`
- **Keep mDNS Reflector STRICTLY DISABLED on:**
  - `VLAN 30 (No-Internet Cameras)` — Cameras must be added by static IP (`10.20.30.x`); never bridge multicast discovery into the isolated camera cage.
  - `VLAN 40 (Guest Wi-Fi)` — Visitors must never discover smart speakers or Home Assistant.

> **Multi-Room Audio Note (Sonos / AirPlay / Cast):**  
> In addition to mDNS (`UDP 5353`), casting across VLAN 10 <-> VLAN 20 requires stateful `Established/Related` return traffic plus explicit initiator permits from `VLAN 10` to `VLAN 20` (control ports `1400`, `8008–8009`, and dynamic media return ports).

---

## 2. Local Split-DNS (Unbound / AdGuard Home)

Create host overrides on your local DNS resolver (`10.20.10.1`) using the reserved `.home.arpa` internal domain (RFC 8375):

```text
ha.home.arpa        A   10.20.10.42
frigate.home.arpa   A   10.20.10.42
nas.home.arpa       A   10.20.10.50
```

Configure DHCP across VLAN 10 and VLAN 20 to hand out `10.20.10.1` (or the local interface gateway) as the primary DNS server, and block outbound `TCP/UDP 53` + `TCP 853` (DoT) on IoT devices if you want to prevent hard-coded external DNS bypasses.

---

## 3. WireGuard Split-Tunnel Client Template (Zero Open Port 8123)

Expose **only** WireGuard (`UDP 51820`) on your WAN firewall—never forward TCP `8123` or `5000` to the public internet.

```ini
# Example Mobile WireGuard Client Configuration (Split-Tunnel)
[Interface]
PrivateKey = <CLIENT_PRIVATE_KEY_GENERATED_LOCALLY>
Address = 10.66.66.2/32
DNS = 10.20.10.1

[Peer]
PublicKey = <ROUTER_WIREGUARD_PUBLIC_KEY>
Endpoint = your-dyndns-domain.example:51820
# Split-tunnel: routes ONLY home subnets + VPN tunnel through WireGuard
AllowedIPs = 10.20.10.0/24, 10.20.20.0/24, 10.66.66.0/24
PersistentKeepalive = 25
```

- **Why `DNS = 10.20.10.1` matters:** Ensures `ha.home.arpa` and internal service names resolve cleanly over cellular 5G while roaming.
- **Why Split-Tunnel (`10.20.10.0/24`) matters:** Normal internet browsing from your phone stays fast on local cellular/Wi-Fi without choking your home upload bandwidth—only traffic bound for Home Assistant, Frigate, and NAS traverses your encrypted tunnel.

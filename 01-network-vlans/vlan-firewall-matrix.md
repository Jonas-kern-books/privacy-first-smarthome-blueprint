# 4-Zone VLAN Architecture & Stateful Firewall Matrix (Chapter 3)

## 1. Blueprint VLAN & Subnet Plan

| VLAN ID | Name | Subnet (CIDR) | Gateway | Purpose & Hosted Devices |
| :--- | :--- | :--- | :--- | :--- |
| **10** | `Trusted LAN` | `10.20.10.0/24` | `10.20.10.1` | Home Assistant (`10.20.10.42`), NAS (`10.20.10.50`), Docker AI/Frigate host, laptops, admin phones |
| **20** | `IoT & Voice` | `10.20.20.0/24` | `10.20.20.1` | ESPHome sensors, voice satellites (`HA Voice PE`, RPi), Shelly/Tasmota, Sonos/Cast speakers |
| **30** | `Cameras (No-WAN)` | `10.20.30.0/24` | `10.20.30.1` | PoE IP cameras (Reolink/Dahua/Hikvision/Amcrest). **Zero internet access.** |
| **40** | `Guest Wi-Fi` | `10.20.40.0/24` | `10.20.40.1` | Visitor phones & laptops (`client isolation` enabled) |

---

## 2. Ordered Stateful Firewall Rules (Top-Down Evaluation)

Apply these rules across OPNsense / pfSense / UniFi Zone-Based Firewall:

| Order | Rule Name | Source | Destination | Ports / Protocol | Action | Notes |
| :---: | :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | Allow Established & Related | `Any` | `Any` | `All` (State: `Established, Related`) | **ALLOW** | Critical: allows IoT/Cameras to reply to connections initiated by HA/Trusted LAN |
| **2** | Trusted Admin Full Internal | `VLAN 10` | `VLAN 10, 20, 30` | `All` | **ALLOW** | Admin & HA/Frigate can initiate to IoT & Cameras |
| **3** | IoT -> HA Core Services Only | `VLAN 20` | `10.20.10.42` | `TCP 1883, 6053, 8123` | **ALLOW** | MQTT, ESPHome API & HA UI for wall tablets/satellites |
| **4** | IoT -> Local DNS/NTP Only | `VLAN 20` | `10.20.20.1` | `UDP/TCP 53, UDP 123` | **ALLOW** | Local Unbound/AdGuard DNS + router NTP time sync |
| **5** | Block IoT -> RFC1918 Lateral | `VLAN 20` | `RFC1918 (10.0.0.0/8, 192.168.0.0/16, 172.16.0.0/12)` | `All` | **DROP** | Prevents compromised IoT devices from scanning NAS/laptops |
| **6** | Cameras -> Local NTP Only | `VLAN 30` | `10.20.30.1` | `UDP 123` | **ALLOW** | Keeps burned-in camera timestamps accurate without WAN |
| **7** | Block Cameras -> All LAN & WAN | `VLAN 30` | `Any` (RFC1918 + WAN) | `All` | **DROP** | **Hard No-Internet Cage.** Only Rule #1 allows Frigate/go2rtc pulls from `.10.42` |
| **8** | Guest -> Block All RFC1918 | `VLAN 40` | `RFC1918` | `All` | **DROP** | Isolates guests from all home servers & IoT |
| **9** | Guest -> Internet WAN Only | `VLAN 40` | `WAN (!RFC1918)` | `All` | **ALLOW** | Visitors get clean internet with zero LAN visibility |

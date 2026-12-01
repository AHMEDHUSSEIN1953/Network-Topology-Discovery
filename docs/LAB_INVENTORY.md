# Lab Inventory

## Purpose and evidence

This inventory records the lab represented by the repository and its packaged GNS3 project. It is based on `README.md`, `docs/LAB_SETUP.md`, the four RouterOS text exports in `configs/`, the GNS3 archive, and the metadata in `discovery.json`.

The committed discovery capture was generated at **2026-11-30 13:51:40 UTC** (16:51:40 in Baghdad, UTC+03:00). It is a saved snapshot, not proof that its values have not changed. On **2026-11-30**, the user started the GNS3 topology and verified basic reachability from PC1 and Alpine; see [BEHAVIOR_TESTS.md](BEHAVIOR_TESTS.md) for the live results and remaining checks.

## Virtual lab components

The GNS3 archive contains 14 nodes and 14 links:

| Quantity | Component | Role / status |
|---:|---|---|
| 4 | MikroTik CHR routers | RouterOS routers arranged in a diamond; QEMU nodes with five adapters each. |
| 3 | GNS3 Ethernet switches | Connect each branch router to its two VPCS endpoints. Active access ports use VLAN 110, 120, or 130 per branch; these are built-in simulator switches, not SNMP-managed switches. |
| 6 | VPCS endpoints | Two endpoints in each routed LAN; startup files set their addresses and gateways. |
| 1 | Cloud node | Connects MikroTik-1 to the host-only management segment. The saved project names the creator's `Ethernet 3` adapter. |
| 1 | Alpine Linux VM | Separate VirtualBox management host; it is not included in the GNS3 archive. The recreated VM was verified as Alpine 3.24.3 on 2026-11-30. |

### Software and versions recorded by the project

| Software | Recorded version / requirement | Availability note |
|---|---|---|
| GNS3 Desktop | 2.2.61 | Version used to save the project. |
| QEMU | 3.1.0 | Local QEMU version recorded by the setup guide. |
| MikroTik CHR / RouterOS | 7.24.6 | The base image `chr-7.24.6.img` and per-router QEMU disk overlays are not included. Import the canvas, select the local base image, and create fresh router disks. |
| VirtualBox | 7.2.22 r175245 | Reported by the user on 2026-11-30. |
| Alpine Linux | 3.24.3 | Verified on the running management VM; VM image is not included. |
| Python | 3.14.10 | Verified on the running Alpine VM. |
| PySNMP | 7.1.22 | Pinned in `requirements.txt`; installed and verified in the Alpine `.venv` on 2026-11-30. |
| Python Graphviz package | 0.21 | Installed and verified in the Alpine `.venv` on 2026-11-30. |
| Graphviz executable | 12.2.1 | `dot -V` was verified on Alpine; the Python Graphviz package is separate. |
| OpenSSH client | 10.3p1 | `ssh -V` was verified on Alpine. |

### Local CHR QEMU template observed

The user's GNS3 template screenshots (2026-11-30) showed template `MikroTik RouterOS 7.24.6`, 256 MB RAM, one vCPU, QEMU binary `C:\Program Files\GNS3\qemu-3.1.0\qemu-system-x86_64w.exe`, HDD boot priority, Power off the VM on close, and Telnet console. HDA uses `chr-7.24.6.img` under `%USERPROFILE%\GNS3\images\QEMU` with an IDE interface; HDB/HDC/HDD are empty and automatic config-disk creation is disabled. The Network tab shows five `e1000` adapters, named Ethernet0–Ethernet4, `Ethernet{0}` name format, automatic base MAC, network-state replication enabled, and legacy networking disabled. The Advanced tab shows `-machine accel=tcg`, Normal priority, CPU throttling off, TPM/UEFI off, linked base VM on, and no kernel/BIOS files. The custom-adapter table confirms all five adapters use `e1000`.

## Addressing inventory

### Management and router links

| Segment | Network | Endpoints |
|---|---|---|
| Host-only management | `192.168.56.0/24` | Alpine `eth0`: `192.168.56.102/24`; MikroTik-1 `ether1`: `192.168.56.105/24` (DHCP client in the export). |
| MikroTik-1 — MikroTik-2 | `10.0.12.0/30` | MikroTik-1 `ether2`: `10.0.12.1`; MikroTik-2 `ether1`: `10.0.12.2`. |
| MikroTik-1 — MikroTik-3 | `10.0.13.0/30` | MikroTik-1 `ether3`: `10.0.13.1`; MikroTik-3 `ether1`: `10.0.13.2`. |
| MikroTik-2 — MikroTik-4 | `10.0.24.0/30` | MikroTik-2 `ether2`: `10.0.24.1`; MikroTik-4 `ether1`: `10.0.24.2`. |
| MikroTik-3 — MikroTik-4 | `10.0.34.0/30` | MikroTik-3 `ether2`: `10.0.34.1`; MikroTik-4 `ether2`: `10.0.34.2`. |
| Alpine NAT | `10.0.3.0/24` | Alpine `eth1`: `10.0.3.15/24`; gateway: `10.0.3.2`. |

### LANs and endpoints

| LAN | Router gateway | VPCS endpoints |
|---|---|---|
| `192.168.110.0/24` | MikroTik-2 `ether3`: `192.168.110.1` | PC1 `192.168.110.11/24`; PC2 `192.168.110.12/24`. |
| `192.168.120.0/24` | MikroTik-3 `ether3`: `192.168.120.1` | PC3 `192.168.120.11/24`; PC4 `192.168.120.12/24`. |
| `192.168.130.0/24` | MikroTik-4 `ether3`: `192.168.130.1` | PC5 `192.168.130.11/24`; PC6 `192.168.130.12/24`. |

The three VPCS default gateways are the matching router addresses shown above. The transit links use OSPFv2 according to the setup guide.

## Discovery and documentation assets

| Asset | What it records or produces |
|---|---|
| `configs/MikroTik-1.rsc` … `configs/MikroTik-4.rsc` | Sanitized RouterOS text exports for the four routers; they are not full binary backups and intentionally omit SNMP community values. |
| `src/snmp_check_routers.py` | Checks SNMP reachability for the configured router targets. |
| `src/snmp_discovery.py` | Reads system identity, interface, LLDP, MikroTik neighbor, and ARP tables over SNMPv2c and writes `discovery.json`. |
| `src/add_neighbor_protocols.py` | Uses SSH to read RouterOS neighbor details and adds the reported discovery protocols to `discovery.json`. |
| `src/render_corrected_topology.py` | Creates the topology image from the captured data and lab design. |
| `discovery.json` | Saved four-router discovery snapshot; its timestamp is listed under Purpose and evidence. |
| `docs/topology_corrected.png` | Generated topology diagram. |
| `docs/gns3_lab_screenshot.png` | Screenshot of the GNS3 canvas. |
| `gns3-project/Network-Topology-Discovery-1.zip` | GNS3 project archive with the 14-node canvas and six VPCS startup files; router disk overlays are intentionally omitted. |
| `docs/LAB_SETUP.md` | Detailed setup, address, interface-mapping, and connectivity notes. |

## Known limitations and follow-up

- The base CHR image and Alpine VM are not packaged, so a second computer needs those separately.
- The public GNS3 archive omits the four per-router QEMU disk overlays to avoid distributing old router state. When importing the canvas, configure the external CHR image in the local template and create fresh router disks before applying the sanitized `.rsc` exports. Configure a new private SNMP community locally.
- `Cloud1` is bound to the creator's `Ethernet 3` name. Rebind it to the host-only adapter connected to Alpine when opening the project elsewhere.
- Python, Graphviz, and OpenSSH executables are available on Alpine. PySNMP 7.1.22 and the Python Graphviz package 0.21 are installed in the project `.venv`.
- The active switch access ports are statically assigned to the branch VLANs listed in [SWITCH_CONFIGURATION.md](SWITCH_CONFIGURATION.md). The built-in Ethernet switches do not provide SNMP switch-port tables; treat their settings as simulator configuration, not data discovered by the collector.
- Discovery is active against the four configured routers. The saved JSON is a point-in-time result; ARP tables may omit idle endpoints.
- A previous community value was exposed in the public repository. On 2026-11-30, the user rotated it on all four routers, removed the old entries after validating the replacement, and confirmed all four collectors still responded. The replacement is not stored here. The RouterOS exports omit community values; configure a private read-only entry locally.

## Related documents

- [Lab setup and connectivity notes](LAB_SETUP.md)
- [Project overview and run instructions](../README.md)


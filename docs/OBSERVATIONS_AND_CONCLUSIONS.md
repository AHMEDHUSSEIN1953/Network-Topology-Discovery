# Observations and Conclusions

## Evidence reviewed

The observations below come from the repository documentation, RouterOS exports, saved discovery JSON, and GNS3 project archive. They are static findings unless marked otherwise.

- The GNS3 archive has 14 nodes and 14 links: four MikroTik QEMU routers, three built-in Ethernet switches, six VPCS endpoints, and one Cloud node.
- Static switch configuration assigns matching access VLANs to each router/endpoint group: VLAN 110, 120, and 130 for the three LANs. The unused switch ports remain at their original VLAN 1 setting.
- A live GNS3 properties screenshot initially showed Switch1 ports 0–7 all set to VLAN 1. The user subsequently reported aligning active ports 0–2 to VLAN 110 on Switch1, VLAN 120 on Switch2, and VLAN 130 on Switch3, then creating snapshot `vlan-baseline-110-120-130`. The updated settings are user-reported rather than independently captured.
- In the VLAN mismatch trial, the user reported that PC1 lost gateway reachability when its access port moved to VLAN 199, while PC2 remained able to reach the same gateway. After restoring the `vlan-baseline-110-120-130` snapshot, the user reported successful gateway pings from both PCs. Raw VPCS transcripts were not supplied.
- Live environment details received on **2026-11-30**: GNS3 2.2.61, QEMU 3.1.0, VirtualBox 7.2.22 r175245, Alpine 3.24.3, Python 3.14.10, Graphviz 12.2.1, and OpenSSH 10.3p1.
- The user's GNS3 QEMU template General tab confirms `MikroTik RouterOS 7.24.6`, 256 MB RAM, one vCPU, and the local `qemu-system-x86_64w.exe` under GNS3's QEMU 3.1.0 folder. Boot priority is HDD; close behavior powers off the VM; console is Telnet. The HDD tab confirms `chr-7.24.6.img` on HDA using IDE; HDB/HDC/HDD are empty and automatic config-disk creation is disabled. The Network tab shows five adapters, Ethernet0–Ethernet4, all using `e1000`, with network-state replication enabled. The Advanced tab shows TCG acceleration, Normal process priority, no CPU throttling, TPM/UEFI disabled, linked base VM enabled, and no separate kernel or BIOS image.
- PySNMP 7.1.22 and Python Graphviz 0.21 were installed in the Alpine project's `.venv` after the initial missing-package check.
- The updated SNMP collector files were copied to Alpine and passed `python -m py_compile`; the helper import is present. This does not test SNMP communication.
- The first live SNMP reachability check timed out, then the check succeeded against all four routers after the community was correctly entered at the hidden prompt. Each router returned RouterOS CHR 7.24.6 (long-term), and a later full table discovery succeeded on all four.
- An earlier SNMP discovery run succeeded on all four routers: six interface rows and 18 LLDP rows per router, with ARP row counts of 16, 12, 8, and 8. That capture was superseded after the remaining PCs generated traffic. Earlier captures were temporarily staged under `outputs/`, but that working folder is not included in the published repository.
- The final SSH neighbor collection succeeded on all four routers, with two neighbors per router reported through CDP, LLDP, and MNDP. Each router's live JSON record contains two SSH-discovered neighbors.
- MikroTik-1 reports SNMP enabled, and its community policy includes a read-only `security=none` entry allowing Alpine's `192.168.56.102/32` source. Its IPv4 input-filter and raw-table counts are both zero. The earlier community value was exposed in a screenshot; the user replaced it on all four routers, removed the old entries only after validation, and confirmed the collector still returned `[OK]` on all four. The replacement value is omitted from project files.
- The refreshed JSON (2026-11-30 13:51:40 UTC; 16:51:40 Baghdad time) contains all six VPCS addresses in their expected branch ARP tables, with two SSH neighbors on each router. The regenerated 633,998-byte PNG was visually reviewed and shows all six PCs connected to their expected switches, along with the four-router transit topology and the three LAN switches.
- The user-started topology screenshot showed green link indicators, PC1 reached its gateway (`192.168.110.1`) in five replies, and Alpine reached MikroTik-1 (`192.168.56.105`) in three replies with no packet loss. Alpine also pinged the three routed router targets successfully (two replies each); its route lookup for `10.0.24.2` selected MikroTik-1 as the next hop.
- On **2026-11-30**, the user reported that all tested local gateway/peer pings and PC1's cross-LAN pings to PC3 and PC5 succeeded. The console output was not included, so this is recorded as a user-reported result.
- The six VPCS startup files match the documented /24 addresses and branch gateways.
- The four RouterOS exports contain the documented transit and LAN addressing, and their OSPF network statements include the transit links, LANs, and MikroTik-1's passive management network.
- The original baseline capture dates from **2026-11-04** and was retained temporarily during local work; it is not included in the published repository. The committed `discovery.json` is the refreshed capture described above.
- Static validation of the archive, VPCS files, RouterOS exports, discovery record count, switch VLAN settings, and Python syntax passed on **2026-11-30**. Initial GNS3, PC1-to-gateway, Alpine-to-router, dependency, full SNMP, SNMP community rotation, SSH collection, image generation, ARP visibility, user-reported branch connectivity, and VLAN mismatch/recovery checks also passed. See [BEHAVIOR_TESTS.md](BEHAVIOR_TESTS.md).

## Conclusions

1. The packaged design, branch VLAN assignments, endpoint startup files, and RouterOS address/OSPF exports are internally consistent at the file level.
2. The project is not self-contained on another computer. It needs an external CHR base image, a local QEMU template, and a host-only adapter mapping for `Cloud1`. Alpine is a separate VM that is not included, and its original release is undocumented.
3. The current discovery snapshot cannot prove the current state of the lab. Refresh it only after the GNS3 and Alpine VMs are running and reachability has been checked.
4. The collected topology is evidence-limited: ARP can omit idle endpoints, and the built-in GNS3 switches do not expose switch-port tables through SNMP. Their VLAN configuration is stored in the GNS3 project and must be reviewed separately; the rendered diagram combines collected router data with known lab wiring and endpoint labels.
5. A previous SNMPv2c community was hard-coded in the collector source and was exposed in the public repository. The current local source reads the community from `SNMP_COMMUNITY` or prompts without echo. The user rotated the router-side value on all four routers and confirmed successful checks after removing the previous entries. Keep the replacement out of screenshots, chat messages, and committed files.

## Verification boundary

Basic SNMP `sysDescr` GETs, full table collection, SSH neighbor collection, all six PC ARP entries, cross-LAN reachability, refreshed rendering, VLAN-mismatch recovery, and the local CHR/QEMU template settings are confirmed. The VLAN result is user-reported without raw console transcripts. Optional test L9 remains unrun. See [BEHAVIOR_TESTS.md](BEHAVIOR_TESTS.md).

## Remaining optional experiment

No required evidence remains for the requested scope. The optional L9 per-router SNMP failure-handling experiment should be performed only in a restorable duplicate lab.


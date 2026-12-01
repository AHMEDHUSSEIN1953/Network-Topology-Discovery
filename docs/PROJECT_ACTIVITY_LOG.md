# Project Activity Log

## Purpose and evidence standard

This log gives the instructor a chronological account of the work performed on the Network Topology Discovery project. It records the purpose of each step, the commands or GUI actions used, and the observed result. Values that function as passwords or SNMP credentials are intentionally omitted. Results identified as **user-reported** were described in chat but their complete terminal transcripts were not supplied.

## 1. Repository review and lab inventory

- Reviewed the existing repository and kept working in it rather than replacing it with a new project.
- Inspected the GNS3 project archive and documented its 14 nodes and 14 links: four MikroTik CHR routers, three built-in Ethernet switches, six VPCS endpoints, and one Cloud node.
- Checked the project switch configuration: the three active LANs use access VLANs 110, 120, and 130. Added a port map and noted that built-in GNS3 switches do not expose switch-port tables through SNMP.
- Checked VPCS startup files, RouterOS text exports, addressing, and OSPF network statements.
- Added the lab inventory, raw query reference, setup/troubleshooting guide, behavior test plan, switch configuration notes, and observations/conclusions document.

## 2. Runtime environment and Alpine management path

The user reported GNS3 2.2.61, QEMU 3.1.0, VirtualBox 7.2.22 r175245, and Alpine Linux 3.24.3. The CHR image filename and QEMU template resource settings were later documented from the user's screenshots in section 11.

Commands shown in the Alpine terminal output:

```sh
cat /etc/alpine-release
ip addr
ip route
ping -c 3 192.168.56.105
ip route get 10.0.24.2
python3 --version
dot -V
ssh -V
```

Observed: Alpine used `192.168.56.102/24` on `eth0` and `10.0.3.15/24` on `eth1`. Its default route used `10.0.3.2`; routes to lab networks used MikroTik-1 at `192.168.56.105`. The ping to MikroTik-1 returned 3/3 replies, and the route lookup for `10.0.24.2` selected MikroTik-1. Alpine also reached the other three routers with 2/2 replies each. Reported versions were Python 3.14.10, Graphviz `dot` 12.2.1, and OpenSSH 10.3p1.

## 3. Python environment and source validation

The first package check reported that PySNMP and the Python Graphviz package were missing. The user created/activated the project virtual environment and installed the requirements:

```sh
. .venv/bin/activate
python -m pip install -r requirements.txt
python -m pip show pysnmp graphviz
```

Observed package versions: PySNMP 7.1.22 and Python Graphviz 0.21. The collector syntax was checked in Alpine:

```sh
python -m py_compile src/snmp_config.py src/snmp_check_routers.py src/snmp_discovery.py
```

The command completed successfully. The collectors now obtain the read community from a local `SNMP_COMMUNITY` environment variable or a no-echo prompt; the value is not stored in the source files.

## 4. SNMP setup and reachability

- Checked MikroTik-1's SNMP service; `/snmp get enabled` returned `true`.
- Reviewed its community policy: read access enabled, write access disabled, and source restricted to Alpine at `192.168.56.102/32`.
- The first collector run timed out on all four routers. After the user entered the matching community at the hidden prompt, the same check returned `[OK]` from all four routers; each reported RouterOS CHR 7.24.6 (long-term).
- During a later credential-rotation attempt, an empty value was submitted once and the collector correctly reported `The SNMP community cannot be empty`. The user then selected the existing non-empty, read-only community from the router list and reran the check; all four routers returned `[OK]` with RouterOS CHR 7.24.6 (long-term).
- MikroTik-4's community table showed an extra record with an empty name at item 2. The working, non-empty read-only record was item 1. The user later removed the empty record while preserving the working record.
- The existing community name was exposed in a user-supplied screenshot. It is not reproduced in this log. The user later replaced it on all routers before publication; see section 9. The replacement remains private.

Collector command:

```sh
python src/snmp_check_routers.py
```

## 5. SNMP discovery and SSH neighbor collection

The user ran:

```sh
python src/snmp_discovery.py
python src/add_neighbor_protocols.py
```

The SNMP discovery completed for all four routers. The initial full capture reported six interface rows and 18 LLDP rows per router, with ARP table row counts of 16, 12, 8, and 8. The SSH collector ultimately returned two router neighbors per router, using CDP, LLDP, and MNDP. One early SSH attempt to MikroTik-3 timed out; a focused query to that router succeeded, and the full collector was rerun successfully on all four.

After pings from the remaining PCs, a refreshed capture generated at **2026-11-30 13:51:40 UTC** (16:51:40 Baghdad time) contained all six VPCS addresses in the expected branch ARP tables: PC1/PC2 behind MikroTik-2, PC3/PC4 behind MikroTik-3, and PC5/PC6 behind MikroTik-4. All four router records retained two SSH neighbors each.

Earlier captures were temporarily staged as `outputs/discovery-before-live.json` and `outputs/discovery-before-all-hosts-refresh.json` during the work. The `outputs/` staging folder is not included in the published repository; the committed `discovery.json` is the refreshed capture.

## 6. Connectivity and endpoint visibility

- A supplied VPCS screenshot showed PC1 receiving five replies from its gateway, `192.168.110.1`.
- The user later reported successful gateway and same-branch peer pings from PC1, PC3, and PC5, plus successful cross-LAN pings from PC1 to PC3 and PC5.
- After a restart caused by a power/UPS outage, the user reported that connectivity checks completed successfully, including gateway pings from PC2, PC4, and PC6. The saved lab files and virtual machine disks were sufficient to resume; the Python packages and project did not need to be reinstalled.
- The full raw VPCS console transcripts were not supplied, so these results are labelled user-reported in the behavior test table.

## 7. Topology rendering

The first rendering attempt created an image but Graphviz warned that `cloud` was not a recognized built-in node shape and displayed a box. The renderer was changed to use a built-in ellipse for the Cloud symbol. The next rendering completed without the shape warning.

The first live ARP snapshot contained only PC1 among the six VPCS endpoints. The remaining endpoint gateway pings were then performed, SNMP was recollected, and the refreshed JSON contained all six VPCS addresses. The final 633,998-byte image was generated from that capture and visually reviewed; it shows all six PCs, four routers, four transit links, three LAN switches, the Cloud, and the host-only management endpoints.

Rendering command:

```sh
python src/render_corrected_topology.py
```

The reviewed image is `docs/topology_corrected.png`. A working copy was also staged under `outputs/`, which is not included in the published repository.

## 8. Current completion state

Completed: project inventory and documentation, package setup, SNMP reachability and collection, SNMP community rotation on all four routers, SSH neighbor collection, branch and cross-LAN connectivity (user-reported), ARP visibility for all six VPCS endpoints, VLAN mismatch and recovery experiment (user-reported), CHR/QEMU template inventory, and a reviewed topology image.

Required documentation and live experiments for the requested scope are complete. The optional per-router SNMP failure-handling test L9 has not been run; only perform it in a restorable duplicate lab.

Optional: test per-router SNMP failure handling only in a restorable duplicate lab. Do not expose passwords, community values, or private keys in screenshots or submitted files.

## 9. SNMP community rotation

On 2026-11-30, a new private read-only SNMP community was added to all four MikroTik routers, restricted to the Alpine collector address and with write access disabled. The collector test returned `[OK]` for MikroTik-1 through MikroTik-4. After that validation, the previous exposed community entries were removed from all four routers. A second collector test again returned `[OK]` for all four routers. The community value is intentionally omitted from this log and from shared artifacts.

Validation command, run from the project virtual environment:

```sh
python src/snmp_check_routers.py
```

## 10. VLAN mismatch experiment preparation

On 2026-11-30, before changing any switch port, the user stopped the GNS3 topology and created the named snapshot `before-vlan-mismatch`. A screenshot of the open Switch1 properties showed ports 0–7 all on VLAN 1, unlike the packaged project's intended active VLANs. The user subsequently reported setting Switch1 ports 0–2 to VLAN 110, Switch2 ports 0–2 to VLAN 120, and Switch3 ports 0–2 to VLAN 130, leaving unused ports at VLAN 1. The user then created `vlan-baseline-110-120-130`, a snapshot of this aligned baseline. The user reports changing only Switch1 Port 1 (PC1) from VLAN 110 to VLAN 199. During the mismatch, PC1's ping to `192.168.110.1` failed while PC2's ping to the same gateway succeeded. After restoring the `vlan-baseline-110-120-130` snapshot, the user reports that both PC1 and PC2 successfully pinged the gateway. L11 therefore passed by user-reported live evidence; raw VPCS transcripts were not supplied.

## 11. CHR QEMU template inspection

On 2026-11-30, the user supplied screenshots of the local GNS3 template's General, HDD, Network, Advanced, and custom-adapter settings. The General tab showed `MikroTik RouterOS 7.24.6`, RAM 256 MB, one vCPU, QEMU binary `C:\Program Files\GNS3\qemu-3.1.0\qemu-system-x86_64w.exe`, HDD boot priority, Power off the VM on close, and Telnet console. The HDD tab showed HDA image `chr-7.24.6.img` under `%USERPROFILE%\GNS3\images\QEMU`, IDE disk interface, empty HDB/HDC/HDD, and automatic config-disk creation disabled. The Network tab showed five adapters, blank first-port-name override, `Ethernet{0}` name format, segment size 0, unset base MAC, Intel Gigabit Ethernet (`e1000`) type, network-state replication enabled, and legacy networking disabled. The Advanced tab showed `-machine accel=tcg`, Normal process priority, CPU throttling disabled, TPM/UEFI disabled, linked base VM enabled, and no initrd/kernel/BIOS image. The custom-adapter table showed Adapter 0–4 named Ethernet0–Ethernet4, all using `e1000`. No settings were changed.

## 12. GitHub publication cleanup

Before preparing the GitHub update, the current RouterOS exports and manual query guide were reviewed for the previously exposed SNMP value. The value was removed from all four `.rsc` exports and from the manual query example; the exports now instruct administrators to configure a private read-only community locally. The replacement community was not added to any file. `.gitignore` was strengthened for local environment files and private keys. The public community value was already rotated on the routers before this cleanup.

The GNS3 archive was also inspected for retained router state. Four QEMU disk overlays were removed while preserving the 14-node/14-link canvas and all six VPCS startup files. The public archive therefore requires the external CHR base image and fresh local router disks; the sanitized `.rsc` exports can then be applied to the new routers. This keeps the old router state out of the downloadable project. The archive structure was statically checked, but a separate re-import and start of the sanitized archive was not performed.


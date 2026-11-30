# GNS3 and Alpine Lab Setup Guide

This guide accompanies [`Network-Topology-Discovery-1.zip`](../gns3-project/Network-Topology-Discovery-1.zip). The archive preserves the GNS3 canvas, its 14 nodes and 14 links, and all six VPCS startup files. It intentionally omits per-router QEMU disk overlays and the external CHR base image so that previously configured router state is not distributed. Import the canvas, install the local CHR image, and create fresh router disks before applying the sanitized configuration exports below.

The Alpine management VM is a separate VirtualBox guest; it is not the GNS3 VM. The archive does not include the Alpine VM or its installation disk. The steps below recreate the documented address plan. The original VM's release was not recorded; the currently running recreation was verified as Alpine 3.24.3 on 2026-11-30.

## Dependencies and portability

The project was saved with GNS3 2.2.61 and local QEMU 3.1.0. Its four QEMU nodes refer to the external image `chr-7.24.6.img`, use 256 MiB RAM, one vCPU, an `e1000` adapter, five Ethernet adapters, an IDE disk interface, and software emulation (`accel=tcg`). The QEMU executable path stored in the project points to the creator's Windows installation and will need to be mapped to the local GNS3/QEMU installation. The CHR base image and Alpine VirtualBox VM are not included in the archive.

The user's local QEMU template was inspected on **2026-11-30**. Its General settings show template name `MikroTik RouterOS 7.24.6`, 256 MB RAM, one vCPU, QEMU binary `C:\Program Files\GNS3\qemu-3.1.0\qemu-system-x86_64w.exe`, HDD boot priority, Power off the VM on close, and a Telnet console. This confirms the local QEMU binary and the main CPU/memory values. The Advanced tab and custom adapter settings are recorded below.

The HDD tab confirms the HDA image is `chr-7.24.6.img`, stored under `%USERPROFILE%\GNS3\images\QEMU`, with an IDE disk interface. HDB, HDC, and HDD are empty; automatic creation of a configuration disk on HDD is disabled. The personal Windows username is omitted from the portable setup path.

The Network tab shows five adapters, a blank first-port-name override, name format `Ethernet{0}`, segment size 0, an unset base MAC (automatically generated), and the global adapter type Intel Gigabit Ethernet (`e1000`). Replicate network connection states in Qemu is enabled; legacy networking mode is disabled. The custom-adapter dialog confirms Adapter 0–4 use port names Ethernet0–Ethernet4 and type `e1000` on every adapter.

The Advanced tab shows `-machine accel=tcg`, Normal process priority, CPU throttling disabled, TPM and UEFI disabled, and linked base VM enabled. Initial RAM disk, kernel image/command line, and BIOS image are blank.

The saved RAM setting is 256 MiB per router. MikroTik's current CHR installation guide recommends at least 1024 MiB. Keep the archived value when first reproducing the original setup; if a CHR node fails to boot or behaves unreliably, raise its memory in the GNS3 template and account for the additional memory required by four routers.

## Install GNS3 and import the project

The archived project uses a local Windows QEMU executable. For the closest reproduction, install GNS3 Desktop with its local server and QEMU support. The GNS3 VM is a separate deployment option; this archive has not been validated against a remote GNS3 server.

1. Install GNS3 Desktop. The project was saved with version 2.2.61; use that version where available for the first import, or make a backup copy of the ZIP before opening it with a different GNS3 release.
2. Obtain the RouterOS CHR x86 image matching the archive's `chr-7.24.6.img` name from MikroTik's official CHR download page. Extract the `.img` from its download archive. Keep the image local; it is not bundled with this repository.
3. In GNS3, configure a local QEMU CHR template that points to the extracted image and matches the archived settings: x86_64, one vCPU, 256 MiB RAM, IDE disk, `e1000` network adapters, and five adapters. If GNS3 reports a missing QEMU executable, map the template to the QEMU binary installed with GNS3 on this computer; do not rely on the original absolute Windows path embedded in the project.
4. Create a VirtualBox host-only network with the management subnet `192.168.56.0/24`. Use this same host-only network for the Alpine VM's first adapter and for `Cloud1` in GNS3. Keep it isolated from a public or untrusted physical LAN.
5. Extract the project ZIP to a new folder, then open `Network-Topology-Discovery-1.gns3` from that extracted folder. If GNS3 asks for a missing CHR image, assign the local CHR image/template configured above.
6. Open `Cloud1` properties and select the host's VirtualBox host-only adapter. The archive binds it to the creator's `Ethernet 3`; that name is machine-specific. The Cloud link connects directly to MikroTik-1; there is no Cloud switch.
7. Start the routers and switches, then start the VPCS nodes. Allow OSPF to converge before testing traffic between LANs.

The packaged GNS3 switches use access VLAN 110 for the `192.168.110.0/24` branch, VLAN 120 for `192.168.120.0/24`, and VLAN 130 for `192.168.130.0/24`. The router-facing and endpoint-facing ports in each branch share that VLAN, so endpoint traffic remains untagged on those access links. See [SWITCH_CONFIGURATION.md](SWITCH_CONFIGURATION.md) for the exact port map and VLAN study steps.

The exact GNS3 menu names can vary by release. The key requirements are that the local server can start the QEMU template, the CHR image is assigned to that template, and `Cloud1` is bound to the same host-only network as Alpine `eth0`.

The ZIP does not make the Windows host-only adapter portable. Rebinding Cloud on another machine is required for management connectivity. The host-only segment must use `192.168.56.0/24` for the documented addresses, or the router/controller targets and SNMP allowed-source address must be updated together.

## Topology and interface mapping

The GNS3 labels `e0`, `e1`, and `e2` are adapter slots 0, 1, and 2; in this CHR template they map to RouterOS `ether1`, `ether2`, and `ether3` respectively.

| Connection | GNS3 interface mapping | Subnet / segment |
|---|---|---|
| Cloud1 — MikroTik-1 | Cloud `Ethernet 3` — MikroTik-1 `e0` / `ether1` | Host-only `192.168.56.0/24` |
| MikroTik-1 — MikroTik-2 | MikroTik-1 `e1` / `ether2` — MikroTik-2 `e0` / `ether1` | `10.0.12.0/30` |
| MikroTik-1 — MikroTik-3 | MikroTik-1 `e2` / `ether3` — MikroTik-3 `e0` / `ether1` | `10.0.13.0/30` |
| MikroTik-2 — MikroTik-4 | MikroTik-2 `e1` / `ether2` — MikroTik-4 `e0` / `ether1` | `10.0.24.0/30` |
| MikroTik-3 — MikroTik-4 | MikroTik-3 `e1` / `ether2` — MikroTik-4 `e1` / `ether2` | `10.0.34.0/30` |
| MikroTik-2 — Switch1 | MikroTik-2 `e2` / `ether3` — Switch1 `e0` | `192.168.110.0/24` |
| MikroTik-3 — Switch2 | MikroTik-3 `e2` / `ether3` — Switch2 `e0` | `192.168.120.0/24` |
| MikroTik-4 — Switch3 | MikroTik-4 `e2` / `ether3` — Switch3 `e0` | `192.168.130.0/24` |

## Address plan

| Device | Interface | Address |
|---|---|---|
| MikroTik-1 | `ether1` / management | `192.168.56.105/24` |
| MikroTik-1 | `ether2` / MikroTik-2 transit | `10.0.12.1/30` |
| MikroTik-1 | `ether3` / MikroTik-3 transit | `10.0.13.1/30` |
| MikroTik-2 | `ether1` / MikroTik-1 transit | `10.0.12.2/30` |
| MikroTik-2 | `ether2` / MikroTik-4 transit | `10.0.24.1/30` |
| MikroTik-2 | `ether3` / LAN gateway | `192.168.110.1/24` |
| MikroTik-3 | `ether1` / MikroTik-1 transit | `10.0.13.2/30` |
| MikroTik-3 | `ether2` / MikroTik-4 transit | `10.0.34.1/30` |
| MikroTik-3 | `ether3` / LAN gateway | `192.168.120.1/24` |
| MikroTik-4 | `ether1` / MikroTik-2 transit | `10.0.24.2/30` |
| MikroTik-4 | `ether2` / MikroTik-3 transit | `10.0.34.2/30` |
| MikroTik-4 | `ether3` / LAN gateway | `192.168.130.1/24` |
| Alpine Linux | `eth0` / host-only | `192.168.56.102/24` |
| Alpine Linux | `eth1` / VirtualBox NAT | `10.0.3.15/24`, gateway `10.0.3.2` |

MikroTik-1's `ether1` is configured as a DHCP client in the exported RouterOS configuration; the lab currently receives `192.168.56.105`. On a different host, ensure the host-only DHCP service reserves that address for MikroTik-1, or assign the target address consistently and update the Python router target and SNMP source restrictions. The discovery scripts target MikroTik-1 at `192.168.56.105` and allow SNMP from Alpine at `192.168.56.102`.

The other routers use OSPFv2 on the transit links. Allow OSPF to converge after starting the routers before testing traffic between LANs.

## Create and configure the Alpine management VM

1. Download an official Alpine Standard ISO for the VM architecture from the [Alpine downloads page](https://alpinelinux.org/downloads/). The original lab release is not recorded; the current recreation was verified with Alpine 3.24.3. Note the release and architecture you install.
2. Create a VirtualBox VM and attach the Alpine ISO. Install Alpine to the VM's virtual disk with `setup-alpine`; choose a persistent disk installation (`sys`) when prompted. Set a local root password and record it privately.
3. Give the VM two network adapters in VirtualBox:

   | VirtualBox adapter | Attached to | Alpine interface / expected address | Purpose |
   |---|---|---|---|
   | Adapter 1 | Host-only network also selected by GNS3 `Cloud1` | `eth0`, static `192.168.56.102/24` | Management path to MikroTik-1. |
   | Adapter 2 | NAT | `eth1`, DHCP; the documented lease is `10.0.3.15/24` with gateway `10.0.3.2` | Internet access for package installation. |

   Do not set a default gateway on `eth0`; the NAT interface should supply the default route. If VirtualBox assigns a different NAT lease, keep the actual lease and gateway shown by Alpine, and record that change. Make sure the host-only DHCP pool does not hand out `192.168.56.102` to another guest. Reserve `192.168.56.105` for MikroTik-1 or assign it consistently, since the scripts target that address.

4. Configure the two interfaces. `setup-interfaces` can prompt for static and DHCP configuration. A reference `/etc/network/interfaces` file is:

   ```text
   auto lo
   iface lo inet loopback

   auto eth0
   iface eth0 inet static
       address 192.168.56.102/24
       up ip route replace 10.0.12.0/30 via 192.168.56.105 dev eth0
       up ip route replace 10.0.13.0/30 via 192.168.56.105 dev eth0
       up ip route replace 10.0.24.0/30 via 192.168.56.105 dev eth0
       up ip route replace 10.0.34.0/30 via 192.168.56.105 dev eth0
       up ip route replace 192.168.110.0/24 via 192.168.56.105 dev eth0
       up ip route replace 192.168.120.0/24 via 192.168.56.105 dev eth0
       up ip route replace 192.168.130.0/24 via 192.168.56.105 dev eth0

   auto eth1
   iface eth1 inet dhcp
   ```

   The `up` lines add persistent routes through MikroTik-1 whenever `eth0` is brought up. The router exports configure MikroTik-1 to advertise the management network as passive in OSPF and configure OSPF on the transit and LAN networks.

   Apply the settings and verify the interface names, host-only path, and routes before running discovery:

   ```sh
   rc-service networking restart
   ip addr
   ip route
   ping -c 3 192.168.56.105
   ip route get 10.0.24.2
   ```

   A failed ping can also mean that ICMP is filtered; the later SNMP check is the decisive test for the collector's protocol.

## Copy the discovery files to Alpine

The GNS3 archive does not contain the Python source. Create a working directory on Alpine:

```sh
mkdir -p /root/Network-Topology-Discovery
```

From a separate Windows PowerShell tab, copy the `src` directory, `requirements.txt`, and the saved `discovery.json` to Alpine. Replace `<repository-path>` with the local repository folder. `scp` will prompt for the SSH password locally; do not put the password in the command or send it in chat.

```powershell
scp -r "<repository-path>\src" "<repository-path>\requirements.txt" "<repository-path>\discovery.json" root@192.168.56.102:/root/Network-Topology-Discovery/
```

Return to the Alpine SSH session and confirm the files arrived:

```sh
cd /root/Network-Topology-Discovery
ls src
```

## Install the discovery dependencies on Alpine

First configure Alpine package repositories (`setup-apkrepos` can select a mirror), then install the operating-system packages needed by this project:

```sh
setup-apkrepos
apk update
apk add python3 py3-pip py3-virtualenv graphviz openssh-client-default
```

`graphviz` supplies the `dot` and `neato` executables; Python's Graphviz package is installed from `requirements.txt`. Create a virtual environment at the repository root and install the pinned Python dependencies there:

```sh
python3 --version
python3 -m venv .venv
. .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
dot -V
ssh -V
```

If `python3 -m venv .venv` reports that `venv` or `ensurepip` is unavailable, install Alpine's `py3-virtualenv` package (`apk add py3-virtualenv`) and create the environment with `virtualenv .venv` instead.

The project README records Python 3.14.10 as the lab version. Compare `python3 --version` with that version before collecting data; Alpine package versions vary by release. If Python 3.14.10 is unavailable from the chosen Alpine release, use a compatible Python environment and record its exact version rather than assuming it matches the original.

## VPCS addresses and ping checks

The packaged `startup.vpc` files configure these addresses automatically when the VPCS nodes start:

| VPCS | Address | Default gateway |
|---|---|---|
| PC1 | `192.168.110.11/24` | `192.168.110.1` |
| PC2 | `192.168.110.12/24` | `192.168.110.1` |
| PC3 | `192.168.120.11/24` | `192.168.120.1` |
| PC4 | `192.168.120.12/24` | `192.168.120.1` |
| PC5 | `192.168.130.11/24` | `192.168.130.1` |
| PC6 | `192.168.130.12/24` | `192.168.130.1` |

After all nodes start, open the PC1 VPCS console and run:

```text
show
ping 192.168.110.1
ping 192.168.120.11
ping 192.168.130.11
```

The first ping checks the local gateway. The other pings check routing to the other two LANs. If the gateway ping fails, check the PC1-to-Switch1 link and MikroTik-2 `ether3`. If cross-LAN pings fail, wait for OSPF convergence and check the router transit links and routes.

## Router configuration exports

Reference exports are in [`../configs/`](../configs/). The public project ZIP has no per-router disk overlays; GNS3 will need the external CHR image to create fresh local router disks. Do not import an `.rsc` export over an already configured router: it contains `add` commands that can create duplicate entries. For a fresh router, transfer the matching `.rsc` file into its RouterOS Files list and run `/import file-name=MikroTik-N.rsc` from that router's console. RouterOS exports do not include the system user's password or SNMP community; set these locally and do not add them to GitHub.

## Run the discovery engine

Alpine Linux is a separate VirtualBox VM and must be connected to the same host-only segment. Ensure it has routes to the transit and LAN subnets through MikroTik-1, SNMPv2c is enabled with a rotated read-only community, and SSH is reachable on all routers. The SNMP scripts prompt for the community without echo when `SNMP_COMMUNITY` is unset. From the repository root, follow the Python setup in the main README and run:

```sh
python src/snmp_check_routers.py
python src/snmp_discovery.py
python src/add_neighbor_protocols.py
python src/render_corrected_topology.py
```

The discovery scripts need a live, reachable lab. They prompt for the SNMP read-only community without echo if `SNMP_COMMUNITY` is not set. The previously exposed community was rotated on all four lab routers and its old entries were removed after the replacement passed validation. For a newly created lab, configure a private read-only community locally; do not commit or send its value. The renderer can also use the committed `discovery.json` to reproduce the diagram without querying routers.

## Troubleshooting

| Symptom | Checks and fix |
|---|---|
| GNS3 reports a missing CHR disk or a QEMU executable error | The project references `chr-7.24.6.img` and the creator's Windows QEMU path. Extract the matching CHR image and assign it to a local QEMU template; map that template to the QEMU binary installed on this computer. |
| A CHR node starts slowly, fails to boot, or is unstable | Confirm the x86_64 image, IDE disk, `e1000` adapter, and template assignment. The archive sets 256 MiB RAM and software emulation; increase CHR memory if required and ensure the host has resources for all four routers. |
| `Cloud1` shows no management traffic | In Cloud properties, select the VirtualBox host-only adapter, not Wi-Fi, Ethernet, or NAT. Confirm Alpine Adapter 1 is attached to the same host-only network and both ends use `192.168.56.0/24`. On Windows, follow GNS3's Cloud troubleshooting guidance for packet-capture drivers and reboot after changing them if required. |
| Alpine has no `eth0` address or the adapters appear reversed | Run `ip addr` and identify interfaces by their VirtualBox adapter order and address. Check that Adapter 1 is host-only and Adapter 2 is NAT, then update `/etc/network/interfaces` to match the observed names. |
| Alpine can reach MikroTik-1 but not the other routers | Check `ip route get <router-address>` and add the lab routes through `192.168.56.105`. In RouterOS, check `/routing ospf neighbor print` and `/ip route print`; wait for OSPF to converge and verify the return routes. |
| `apk update` cannot reach a mirror | Check that `eth1` has its NAT address, a default route, and working DNS. Review `/etc/resolv.conf` and `/etc/apk/repositories`; use a repository for the installed Alpine release. |
| SNMP collection times out | Confirm SNMP is enabled, the community matches exactly and permits source `192.168.56.102/32`, the community uses `security=none` for SNMPv2c, and no firewall rule drops UDP/161. The Python collectors prompt without echo when `SNMP_COMMUNITY` is unset. The previously exposed community was rotated on all four routers on 2026-11-30; keep its replacement private. |
| SSH collection fails or host-key verification appears | Confirm SSH service access and the `admin` account on each router. On first connection, verify the host key before accepting it. If a router was deliberately rebuilt and its host key changed, remove only that router's stale entry with `ssh-keygen -R <router-address>`, then verify the new fingerprint. |
| Graph rendering reports that `dot` or `neato` is missing | Install the Alpine `graphviz` package and verify with `dot -V` and `neato -V`. If Python reports `No module named graphviz`, activate `.venv` and install `requirements.txt` there. |
| Cross-LAN VPCS pings fail | Check the local gateway ping first, then OSPF neighbors and routes on the routers. Wait for OSPF convergence and confirm the links use the interface mapping and /30 addresses in this guide. |
| Router configuration import creates duplicate entries | Do not import an `.rsc` export over a router that already has the lab configuration. The sanitized exports use `add` commands; use them only on a fresh router after reviewing the file. Configure a private SNMP read-only community locally because community values are intentionally omitted. |

## Official references

- [GNS3 Windows installation](https://docs.gns3.com/docs/getting-started/installation/windows), [local server setup wizard](https://docs.gns3.com/docs/getting-started/setup-wizard-local-server), and [Cloud connectivity guide](https://docs.gns3.com/docs/using-gns3/advanced/connect-gns3-internet)
- [GNS3 troubleshooting FAQ](https://docs.gns3.com/docs/troubleshooting-faq/troubleshoot-gns3)
- [Oracle VirtualBox User Manual](https://download.virtualbox.org/virtualbox/7.0.24/UserManual.pdf) (networking and host-only adapters)
- [Alpine installation handbook](https://docs.alpinelinux.org/user-handbook/0.1a/Installing/manual.html), [network interface setup](https://github.com/alpinelinux/alpine-conf/blob/master/doc/setup-interfaces.8.scd), and [package management](https://docs.alpinelinux.org/user-handbook/0.1a/Working/apk.html)
- [Alpine v3.24 `py3-virtualenv` package](https://pkgs.alpinelinux.org/package/v3.24/main/x86_64/py3-virtualenv)
- [MikroTik CHR installation manual](https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/install/chr-installation/) and [official CHR downloads](https://mikrotik.com/download/chr)

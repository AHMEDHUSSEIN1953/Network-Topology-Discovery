# Network Topology Discovery

A documented GNS3 research lab that collects router information from four MikroTik CHR devices, enriches the results with RouterOS neighbor data, and renders a topology diagram.

The project combines SNMPv2c collection, SSH-based neighbor discovery, saved JSON evidence, and a Graphviz renderer. It also documents the lab inventory, switch VLAN configuration, setup procedure, raw queries, experiments, and conclusions.

## Project overview

The discovery workflow is:

1. Check SNMP reachability to all four routers.
2. Collect system, interface, LLDP, MikroTik neighbor, and ARP data into `discovery.json`.
3. Enrich router adjacencies with RouterOS `/ip/neighbor` data over SSH.
4. Render the saved data and known lab wiring into a topology image.

The built-in GNS3 switches are not SNMP-managed. Their VLAN assignments and port connections are documented from the project configuration; the collector does not claim to retrieve switch port tables.

## Topology

![Discovered network topology](docs/topology_corrected.png)

The lab has four MikroTik CHR routers in a diamond, three branch LANs, six VPCS endpoints, three GNS3 Ethernet switches, and an Alpine management VM connected through a host-only segment.

### Address plan

| Segment | Network | Gateway or link endpoints | VLAN |
|---|---|---|---:|
| Branch 1, behind MikroTik-2 | `192.168.110.0/24` | `192.168.110.1` | 110 |
| Branch 2, behind MikroTik-3 | `192.168.120.0/24` | `192.168.120.1` | 120 |
| Branch 3, behind MikroTik-4 | `192.168.130.0/24` | `192.168.130.1` | 130 |
| Management | `192.168.56.0/24` | Alpine `192.168.56.102`; MikroTik-1 `192.168.56.105` | — |
| MikroTik-1 ↔ MikroTik-2 | `10.0.12.0/30` | `.1` ↔ `.2` | — |
| MikroTik-1 ↔ MikroTik-3 | `10.0.13.0/30` | `.1` ↔ `.2` | — |
| MikroTik-2 ↔ MikroTik-4 | `10.0.24.0/30` | `.1` ↔ `.2` | — |
| MikroTik-3 ↔ MikroTik-4 | `10.0.34.0/30` | `.1` ↔ `.2` | — |

The actual GNS3 workspace is preserved in [the lab screenshot](docs/gns3_lab_screenshot.png). See [switch port and VLAN assignments](docs/SWITCH_CONFIGURATION.md) for the exact interface map.

## Quick start

### Requirements

- GNS3 Desktop 2.2.61 and QEMU 3.1.0 for the recorded setup.
- MikroTik CHR / RouterOS 7.24.6 image. The image is external and is not included in this repository.
- Alpine Linux management VM or another authorized Linux host with routes to the lab.
- Python 3.14 or compatible, packages in `requirements.txt`, the Graphviz executable, and an OpenSSH client.
- Four reachable routers with SNMP read access and RouterOS neighbor discovery enabled.

The recorded QEMU template uses `chr-7.24.6.img`, x86_64, 256 MB RAM, one vCPU, five `e1000` adapters, an IDE disk, and software emulation (`-machine accel=tcg`). Its local binary path and remaining template fields are recorded in [the setup guide](docs/LAB_SETUP.md).

### Install Python dependencies

On Alpine/Linux:

```sh
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
```

On Windows PowerShell:

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

### Run discovery

Run these commands from the repository root:

```sh
python src/snmp_check_routers.py
python src/snmp_discovery.py
python src/add_neighbor_protocols.py
python src/render_corrected_topology.py
```

The SNMP scripts read `SNMP_COMMUNITY` from the local environment or prompt for it without echoing when it is unset. The SSH step may prompt for the RouterOS account password and first-connection host-key confirmation. Back up `discovery.json` before recollecting; the discovery script replaces it. The renderer writes `topology_corrected.png` in the current project directory. Copy that image to `docs/topology_corrected.png` to refresh the README preview.

## Repository map

| Path | Purpose |
|---|---|
| `src/` | SNMP configuration, reachability, discovery, SSH enrichment, and rendering scripts. |
| `configs/` | Sanitized RouterOS text exports for the four routers. SNMP community values are intentionally omitted. |
| `gns3-project/` | GNS3 canvas and VPCS startup files. CHR disk overlays and the base image are not bundled; create fresh router disks locally. |
| `discovery.json` | Saved live discovery capture; refresh it only while the lab is running and reachable. |
| `requirements.txt` | Python dependencies for the collectors and renderer. |
| `docs/` | Inventory, setup, raw queries, switch configuration, tests, conclusions, activity log, and project images. |

## Project documentation

| Document | Contents |
|---|---|
| [Lab inventory](docs/LAB_INVENTORY.md) | Devices, software versions, addresses, artifacts, and portability notes. |
| [Setup and troubleshooting](docs/LAB_SETUP.md) | GNS3 import, QEMU/CHR template, Alpine VM, connectivity, and recovery guidance. |
| [Raw queries](docs/RAW_QUERIES.md) | SNMP OIDs, router targets, SSH command, and manual query equivalents. |
| [Switch configuration](docs/SWITCH_CONFIGURATION.md) | Port map, access VLANs, and switch telemetry limitations. |
| [Behavior tests](docs/BEHAVIOR_TESTS.md) | Static checks and live experiment steps/results. |
| [Observations and conclusions](docs/OBSERVATIONS_AND_CONCLUSIONS.md) | Evidence-based findings and stated verification limits. |
| [Project activity log](docs/PROJECT_ACTIVITY_LOG.md) | Chronological record of commands, configuration changes, test outcomes, and decisions. |

## Test status and evidence

The required experiments are recorded as completed in [BEHAVIOR_TESTS.md](docs/BEHAVIOR_TESTS.md). The VLAN mismatch test showed PC1 losing gateway access while PC2 remained reachable; both PCs regained access after restoring the saved baseline. Some ping outcomes were reported by the user without raw VPCS transcripts, and the documents label them accordingly. Optional test L9, which tests per-router SNMP failure handling, was not run.

The diagram uses collected router data together with known GNS3 wiring and configured endpoint labels. ARP visibility depends on host traffic, and the built-in switches do not expose their VLAN or port tables through the project's SNMP collectors.

## Security and portability

- The previously exposed SNMP community was rotated on all four routers, and the old entries were removed after the replacement passed the collector check. The replacement value is not stored in this repository.
- RouterOS exports in `configs/` omit SNMP community values. Configure a private, read-only community locally after importing an export, and restrict its source to the management host.
- Never commit SNMP communities, router passwords, SSH keys, or local `.env` files. The `.gitignore` excludes `.env` and virtual environments.
- The archive contains the topology and six VPCS startup files, but no CHR disk overlays or CHR base image. Install the external CHR image and let GNS3 create fresh local router disks, then apply the sanitized router exports and local SNMP settings. Point the QEMU template to the local QEMU executable and bind `Cloud1` to the host-only adapter. Alpine is a separate VM and is not included.

See [LAB_SETUP.md](docs/LAB_SETUP.md) for the complete reproducibility procedure and [PROJECT_ACTIVITY_LOG.md](docs/PROJECT_ACTIVITY_LOG.md) for the work history.

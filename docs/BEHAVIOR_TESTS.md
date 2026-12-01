# Practical Experiments and Behavior Tests

## Scope and run status

This plan covers the GNS3 topology, VPCS connectivity, Alpine management path, SNMP collection, SSH neighbor collection, and offline rendering. Run live tests only in this isolated lab. Save a copy of `discovery.json` before recollecting data, because `src/snmp_discovery.py` overwrites it.

The initial static review did not have a running lab. On 2026-11-30, the user started the GNS3 topology and connected to Alpine over SSH; successful live checks are recorded below. Full SNMP discovery, SSH collection, offline rendering, branch connectivity, ARP visibility, SNMP community rotation, and VLAN mismatch/recovery succeeded. The final VPCS ping outcomes were user-reported without raw transcripts.

## Static validation performed

| Check | Expected | Result |
|---|---|---|
| GNS3 archive structure | 14 nodes and 14 links: four QEMU routers, three Ethernet switches, six VPCS nodes, and one Cloud node. | **Passed** |
| Switch VLAN assignments | Active router and endpoint ports on Switch1/2/3 use access VLAN 110/120/130 respectively; unused ports stay at VLAN 1. | **Passed** |
| VPCS startup files | All six startup files use the documented endpoint IP addresses, /24 masks, and branch gateways. | **Passed** |
| RouterOS exports | Four router exports contain the documented transit/LAN addresses and matching OSPF network statements. | **Passed** |
| SNMP credential handling | Both collectors obtain the community through `src/snmp_config.py` from a local environment variable or a no-echo prompt; no credential literal remains in the current collector files. | **Passed (static source check)** |
| Saved discovery structure | `discovery.json` contains four router records. | **Passed** |

These are checks of the packaged project and configuration files. They do not prove that a router boots or that packets pass through the running lab.

## Live experiments

Run these from a powered-on GNS3 project and the Alpine VirtualBox management VM. Record the date, software versions, commands, and observed output. Redact SNMP community values, passwords, and SSH private keys.

| ID | Experiment | Steps | Expected behavior | Status |
|---|---|---|---|---|
| L1 | Boot and node state | Open the extracted `.gns3` project, assign the CHR image and local QEMU template, start the routers, switches, and VPCS nodes. | All 14 nodes start; the four routers show their expected interfaces and addresses. | **Passed by live functional evidence:** all four routers responded to discovery; all six VPCS endpoints reached their branch gateways; cross-LAN pings succeeded. |
| L2 | Local and routed VPCS traffic | In PC1, run `show`, then ping `192.168.110.1`, `192.168.120.11`, and `192.168.130.11`. | The gateway responds; cross-LAN endpoints respond after OSPF converges. | **Passed (user reports all pings succeeded)** |
| L3 | Alpine management path | Check `ip addr` and `ip route`; ping `192.168.56.105` and the three routed router targets; check `ip route get 10.0.24.2`. | Alpine uses `192.168.56.102/24` on host-only `eth0`, NAT supplies the default route on `eth1`, and routes to all four routers work through MikroTik-1. | **Passed** |
| L4 | SNMP reachability | From the repository root, run `python src/snmp_check_routers.py`; it securely prompts for the community if `SNMP_COMMUNITY` is unset. | Four `[OK]` results, one per configured router. Record any `[FAIL]` and its cause. | **Passed after rotation:** all four responded using the replacement read-only community; the previous exposed entries were removed after validation. |
| L5 | SNMP discovery | Back up `discovery.json`, then run `python src/snmp_discovery.py`; it securely prompts for the community if needed. | The JSON has four router records and a new UTC timestamp. A router error is recorded against that router while collection continues. | **Passed: all four collected** |
| L6 | SSH neighbor collection | Run `python src/add_neighbor_protocols.py` and inspect `routeros_neighbors` in the JSON. | SSH-successful routers have a neighbor list with reported identities, interfaces, and discovery protocols; SSH failures are recorded per router. | **Passed: all four returned two neighbors** |
| L7 | Offline rendering | With the saved discovery file, run `python src/render_corrected_topology.py`. | A topology image is produced from the saved data. Open it and compare router adjacencies with the GNS3 design. | **Passed:** reviewed image shows all six PCs, four routers, four transit links, and three LAN switches. |
| L8 | ARP visibility | Keep the pre-ping capture as the baseline. From PC2, PC4, and PC6, ping their branch gateways, then recollect SNMP and compare each branch router's ARP rows. | The three remaining VPCS endpoints appear in the refreshed ARP tables and topology image; record any address that remains absent. | **Passed:** refreshed ARP tables contain all six VPCS addresses on the expected branch routers, and the generated image displays all six PCs. |
| L9 | Per-router SNMP failure handling | Only in a saved duplicate of the lab, temporarily block SNMP access to one router, run discovery, then restore access and recollect. | The affected router receives an `error` field; collection continues for the other routers. After restoration, the error clears on a fresh successful collection. | Not run |
| L10 | Branch VLAN positive check | Start the packaged project. From PC1, PC3, and PC5, ping the local gateway and the other PC on that same branch. Then from PC1 ping `192.168.120.11` and `192.168.130.11`. | Each PC reaches its local gateway and branch peer. The two remote LAN addresses remain reachable through the routers after OSPF converges. | **Passed (user reports all pings succeeded)** |
| L11 | Access VLAN mismatch and recovery | In a duplicate project or a snapshot-protected run, confirm active ports 0–2 use VLAN 110/120/130 on Switch1/2/3. Then change only Switch1 `Ethernet1` (PC1) from access VLAN 110 to access VLAN 199. Start the nodes and ping from PC1 and PC2 to `192.168.110.1`. Restore the baseline and repeat. | With the mismatch, PC1 cannot reach its gateway while PC2 still can. After restoration, both PCs reach the gateway again. | **Passed by user-reported live evidence:** PC1 failed and PC2 succeeded during the mismatch; both succeeded after restoring the baseline snapshot. Raw VPCS transcripts were not supplied. |

For L1 through L3, use the setup and connectivity steps in [LAB_SETUP.md](LAB_SETUP.md). For L4 through L6, use the query reference in [RAW_QUERIES.md](RAW_QUERIES.md). For L10 and L11, see the port map in [SWITCH_CONFIGURATION.md](SWITCH_CONFIGURATION.md). Do not run L9 against a lab that has no restorable configuration or snapshot; run L11 only in a duplicate project and restore the VLAN after the observation.

## Live results received

- GNS3 2.2.61, VirtualBox 7.2.22 r175245, and QEMU 3.1.0 were reported. The topology screenshot showed the expected routers, switches, VPCS nodes, and green link indicators.
- A later Switch1 properties screenshot showed ports 0–7 set to VLAN 1. The user subsequently reported aligning the active ports: Switch1 ports 0–2 to VLAN 110, Switch2 ports 0–2 to VLAN 120, and Switch3 ports 0–2 to VLAN 130. A snapshot of this baseline was created before starting the L11 mismatch phase.
- During the L11 mismatch phase, the user reported that PC1 could not ping `192.168.110.1` after its access port was changed to VLAN 199, while PC2 could still ping the same gateway. After restoring the baseline snapshot, the user reported successful pings from both PCs. This matches the expected mismatch and recovery behavior; raw VPCS transcripts were not supplied.
- PC1 pinged `192.168.110.1` successfully in five replies.
- On 2026-11-30, the user reported successful pings from each tested branch PC to its gateway and same-branch peer, and successful cross-LAN pings from PC1 to PC3 and PC5. Raw console output was not provided, so this result is recorded as user-reported.
- Alpine 3.24.3 reported `eth0` at `192.168.56.102/24` and `eth1` at `10.0.3.15/24`. Its default route uses the NAT gateway `10.0.3.2`; routes to the lab transit and LAN networks use `192.168.56.105` via `eth0`.
- Alpine pinged `192.168.56.105` successfully (3 replies, 0% loss), and `ip route get 10.0.24.2` selected the expected MikroTik-1 route.
- Alpine pinged `10.0.12.2`, `10.0.13.2`, and `10.0.24.2` successfully (2/2 replies per target, 0% loss), confirming routed reachability to the other routers.
- Alpine reported Python 3.14.10, Graphviz `dot` 12.2.1, and OpenSSH 10.3p1.
- The initial `python3 -m pip show pysnmp graphviz` reported both Python packages missing. After transferring the project and installing `requirements.txt` into `.venv`, the user verified PySNMP 7.1.22 and Python Graphviz 0.21.
- `python -m py_compile` completed successfully for `snmp_config.py`, `snmp_check_routers.py`, and `snmp_discovery.py` in the Alpine `.venv`. The collector files import the runtime credential helper; this verifies syntax and wiring, not live SNMP access.
- The first live `snmp_check_routers.py` run received no SNMP response from any of the four routers. At that point, the cause was not yet known. The issue was later resolved by entering the configured community correctly; subsequent checks and full collection succeeded on all four routers.
- On MikroTik-1, `/snmp get enabled` returned `true`. A community-policy check showed an entry allowing `192.168.56.102/32` with read access, no write access, and `security=none`. Its value was exposed in a screenshot and was later rotated on all four routers.
- MikroTik-1 reported zero IPv4 firewall filter rules in the `input` chain and zero IPv4 firewall raw rules.
- After manually entering the community name from the permitted router record, the user reran `snmp_check_routers.py` and received `[OK]` from all four routers; each returned RouterOS CHR 7.24.6 (long-term). This confirms SNMP reachability and `sysDescr` GETs, but not full table collection.
- The replacement community was added to all four routers with read access restricted to Alpine `192.168.56.102/32` and write access disabled. The first post-change reachability check returned `[OK]` on all four routers. After the old exposed entries were removed, a second check again returned `[OK]` on all four. Community values are intentionally omitted.
- The first `add_neighbor_protocols.py` attempt collected two neighbors from MikroTik-1, MikroTik-2, and MikroTik-4, but timed out on MikroTik-3 (`10.0.13.2`) after 25 seconds. A focused SSH command to MikroTik-3 later succeeded and returned two neighbors (MikroTik-1 and MikroTik-4) with CDP, LLDP, and MNDP.
- After preserving the partial file, the collector was rerun successfully on all four routers and updated `discovery.json`; each router reported two neighbors using CDP, LLDP, and MNDP.
- A subsequent `snmp_discovery.py` run succeeded on all four routers and saved `discovery.json` on Alpine. Reported counts were six interface rows and 18 LLDP rows per router; ARP rows were 16, 12, 8, and 8. The refreshed file was copied into the Windows repository. Earlier captures were staged under `outputs/` during the work, but that folder is not included in the published repository.
- After gateway pings from PC2, PC4, and PC6, a new discovery capture (2026-11-30 13:51:40 UTC; 16:51:40 Baghdad time) contains both VPCS addresses in each branch ARP table: PC1/PC2 on MikroTik-2, PC3/PC4 on MikroTik-3, and PC5/PC6 on MikroTik-4. All four routers still have two SSH neighbors each.
- An initial rendered image reflected an incomplete ARP capture. After all six VPCS endpoints appeared in the refreshed data, the topology was rendered again as a 633,998-byte PNG and visually reviewed; it shows all six PCs, the four routers, four transit links, three LAN switches, and the Cloud without a shape warning. The final PNG is saved in `docs/topology_corrected.png`.

## Current live-test limitation

The GNS3 topology, Alpine management path, Python dependencies, SNMP collector syntax and community rotation, full SNMP discovery, SSH neighbor collection, branch connectivity, ARP visibility, refreshed rendering, VLAN mismatch recovery, and CHR/QEMU template settings have now been checked. The latest data and image include all six PCs. Optional test L9 (per-router SNMP failure handling) remains unrun.

The published GNS3 ZIP was statically inspected after security cleanup: it contains one `.gns3` canvas, 14 nodes, 14 links, and six VPCS startup files, with no QEMU disk overlays. Importing and starting this sanitized ZIP on a separate GNS3 workspace was not repeated; GNS3 must be pointed at a locally available CHR image before the router nodes can run.


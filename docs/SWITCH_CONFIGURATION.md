# Built-in GNS3 Switch Configuration

## Purpose

The lab has one LAN behind each of MikroTik-2, MikroTik-3, and MikroTik-4. The GNS3 project now assigns a separate access VLAN to the active ports in each branch. This makes VLAN membership a documented and testable part of the lab while preserving the existing router and VPCS addressing.

The VLAN number follows the third octet of the branch subnet:

| Branch | Subnet | Gateway | Switch | VLAN |
|---|---|---|---|---:|
| MikroTik-2 | `192.168.110.0/24` | `192.168.110.1` | Switch1 | 110 |
| MikroTik-3 | `192.168.120.0/24` | `192.168.120.1` | Switch2 | 120 |
| MikroTik-4 | `192.168.130.0/24` | `192.168.130.1` | Switch3 | 130 |

## Port assignments in the packaged project

GNS3 switch port numbers below are the `EthernetN` ports shown in the switch properties. The archive uses port 0 for the router and ports 1–2 for the two PCs in that branch.

| Switch | Port | Connected device | Mode | VLAN/PVID |
|---|---:|---|---|---:|
| Switch1 | 0 (`Ethernet0`) | MikroTik-2 `ether3` | access | 110 |
| Switch1 | 1 (`Ethernet1`) | PC1 | access | 110 |
| Switch1 | 2 (`Ethernet2`) | PC2 | access | 110 |
| Switch2 | 0 (`Ethernet0`) | MikroTik-3 `ether3` | access | 120 |
| Switch2 | 1 (`Ethernet1`) | PC3 | access | 120 |
| Switch2 | 2 (`Ethernet2`) | PC4 | access | 120 |
| Switch3 | 0 (`Ethernet0`) | MikroTik-4 `ether3` | access | 130 |
| Switch3 | 1 (`Ethernet1`) | PC5 | access | 130 |
| Switch3 | 2 (`Ethernet2`) | PC6 | access | 130 |

Ports 3–7 on each switch are unused and remain access VLAN 1. Do not connect new nodes to those ports without assigning the intended VLAN first.

## Why this does not alter endpoint addressing

Each active port in a branch is an access port with the same PVID. Under the GNS3 built-in switch model, frames between access ports with matching PVIDs are forwarded as-is, so the router and VPCS endpoints continue to exchange ordinary untagged Ethernet frames. Inter-branch traffic is routed by the MikroTik routers using the existing IP subnets and OSPF configuration. GNS3 documents the PVID behavior and access-port forwarding rules in its [built-in hub and switch guide](https://docs.gns3.com/docs/using-gns3/advanced/hubs-and-switches).

## What this lets us evaluate

- Whether the archive contains the intended VLAN membership for each branch.
- Whether a wrong access VLAN prevents a PC from reaching its branch gateway.
- Whether restoring the correct VLAN restores gateway access.
- Whether router-based communication between different IP subnets still works.

Use [BEHAVIOR_TESTS.md](BEHAVIOR_TESTS.md) for the static check and the positive and negative live experiments. For a negative test, use a duplicate project and move only PC1's Switch1 port to VLAN 199; the gateway-facing and PC2-facing ports remain in VLAN 110. Restore the port to VLAN 110 after observing the result.

## Limits of these built-in switches

These are GNS3's built-in Layer 2 switch nodes. They have no device CLI or SNMP agent, so the collector cannot retrieve their running configuration, MAC address table, port counters, STP state, or VLAN table. This addition makes the configured VLAN intent available for manual inspection and lab tests; it does not make the switches discoverable by the project's SNMP scripts. Use a managed switch appliance if the study later requires switch telemetry or CLI configuration auditing.

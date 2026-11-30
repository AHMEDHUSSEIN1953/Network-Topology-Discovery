# Raw Queries

## Scope and collection status

This reference documents the queries implemented by the repository scripts. It was derived from `src/snmp_check_routers.py`, `src/snmp_discovery.py`, and `src/add_neighbor_protocols.py`. On 2026-11-30, live reachability and full SNMP table collection succeeded against all four routers. SSH neighbor collection also succeeded on all four routers, with two neighbors reported per router using CDP, LLDP, and MNDP. See [BEHAVIOR_TESTS.md](BEHAVIOR_TESTS.md) for live counts and status.

The scripts target four lab routers and use SNMPv2c over UDP port 161. The collector sets a two-second timeout and one retry. SNMPv2c community values are shared secrets sent without encryption; restrict access to the management segment and use a read-only account. The scripts read `SNMP_COMMUNITY` from the local environment or prompt without echo when it is unset. On 2026-11-30, the previously exposed value was rotated on all four routers and the old entries were removed after the replacement passed the collector check. The replacement is intentionally absent from this repository.

## Router targets

| Router | Target address | Purpose |
|---|---|---|
| MikroTik-1 | `192.168.56.105` | Host-only management address. |
| MikroTik-2 | `10.0.12.2` | Transit address toward MikroTik-1. |
| MikroTik-3 | `10.0.13.2` | Transit address toward MikroTik-1. |
| MikroTik-4 | `10.0.24.2` | Transit address toward MikroTik-2. |

The Alpine management host must have routes to all four targets and be permitted by each router's SNMP access rules.

## SNMP OIDs used by the collector

`snmp_check_routers.py` sends one GET for `sysDescr.0` to each router and prints a success or failure line. `snmp_discovery.py` sends GET requests for the two scalar values below, then walks each listed table. Table walks are limited to 300 returned rows per table.

| Name in JSON | Operation | Numeric OID | Data requested |
|---|---|---|---|
| `sysName` | GET | `1.3.6.1.2.1.1.5.0` | Router system name. |
| `sysDescr` | GET | `1.3.6.1.2.1.1.1.0` | Router system description. |
| `interfaces` | WALK | `1.3.6.1.2.1.31.1.1.1.1` | Interface names from IF-MIB. |
| `lldp_local_ports` | WALK | `1.0.8802.1.1.2.1.3.7.1` | LLDP local port table. |
| `lldp_remote` | WALK | `1.0.8802.1.1.2.1.4.1.1` | LLDP remote neighbor table. |
| `lldp_remote_management` | WALK | `1.0.8802.1.1.2.1.4.2.1` | LLDP remote management addresses. |
| `mikrotik_neighbors` | WALK | `1.3.6.1.4.1.14988.1.1.11.1` | MikroTik proprietary neighbor table. |
| `arp` | WALK | `1.3.6.1.2.1.4.22.1` | IPv4 ARP / `ipNetToMedia` table. |

The discovery script records walked rows as numeric OID/value pairs in `discovery.json`; it does not require MIB files to resolve symbolic names.

## Manual Net-SNMP equivalents

Run from Alpine or another authorized management host after installing the Net-SNMP client. These examples assume `SNMP_COMMUNITY` has already been set privately in the current shell. For routine collection, use the Python scripts, which prompt for the value without echo when it is unset. The `-c` option supplies the community to the Net-SNMP client process.

```sh
# SNMP_COMMUNITY must already be set privately in this shell; this example contains no value.
TARGET=192.168.56.105

# Confirm SNMP reachability and identify the router.
snmpget -v2c -c "$SNMP_COMMUNITY" -On -t 2 -r 1 "$TARGET" 1.3.6.1.2.1.1.5.0
snmpget -v2c -c "$SNMP_COMMUNITY" -On -t 2 -r 1 "$TARGET" 1.3.6.1.2.1.1.1.0

# Read one table at a time; repeat with another router target as needed.
snmpwalk -v2c -c "$SNMP_COMMUNITY" -On -t 2 -r 1 "$TARGET" 1.3.6.1.2.1.31.1.1.1.1
snmpwalk -v2c -c "$SNMP_COMMUNITY" -On -t 2 -r 1 "$TARGET" 1.0.8802.1.1.2.1.4.1.1
snmpwalk -v2c -c "$SNMP_COMMUNITY" -On -t 2 -r 1 "$TARGET" 1.3.6.1.4.1.14988.1.1.11.1
snmpwalk -v2c -c "$SNMP_COMMUNITY" -On -t 2 -r 1 "$TARGET" 1.3.6.1.2.1.4.22.1

unset SNMP_COMMUNITY
```

Change `TARGET` to another address from the router table to query that router. `-On` keeps the output in numeric OID form, while `-t 2 -r 1` matches the script timeout and retry count.

## SSH neighbor query

`src/add_neighbor_protocols.py` runs the following RouterOS command for each configured router over SSH as `admin`:

```sh
ssh -T -o ConnectTimeout=8 admin@192.168.56.105 "/ip/neighbor/print detail"
```

Use the other target addresses from the table for the remaining routers. The script allows up to 25 seconds for each SSH process. RouterOS may prompt for the account password and, on first connection, SSH may ask to confirm the host key. Do not place router passwords in this document or in Git.

The script parses each neighbor block into these fields in `discovery.json`:

| JSON field | RouterOS neighbor value |
|---|---|
| `identity` | Neighbor identity. |
| `address` | IPv4 address, or the reported address if IPv4 is absent. |
| `mac_address` | Neighbor MAC address. |
| `local_interface` | Local interface on the querying router. |
| `remote_interface` | Interface reported by the neighbor. |
| `discovered_by` | Reported discovery protocols, such as CDP, LLDP, or MNDP. |

## Output and interpretation

- `snmp_check_routers.py` prints `[OK]` with the router description or `[FAIL]` with the error.
- `snmp_discovery.py` writes `generated_at_utc`, one record per router, system values, and the SNMP table rows to `discovery.json`. A failure for one router is stored in that router's `error` field while collection continues for the others.
- `add_neighbor_protocols.py` adds `routeros_neighbors` on SSH success or an `ssh_error` field on failure. A successful later query clears a stale `ssh_error`.
- An empty LLDP, MikroTik-neighbor, or ARP table is a valid query result. It can mean that the protocol is disabled, there is no neighbor to report, or an endpoint has not communicated recently; it does not by itself prove that a physical link is absent.

## Related documents

- [Lab inventory](LAB_INVENTORY.md)
- [Lab setup and connectivity notes](LAB_SETUP.md)
- [Project overview and run instructions](../README.md)

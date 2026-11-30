"""Read SNMP credentials at runtime without storing them in the repository."""

import getpass
import os


def get_snmp_community():
    """Return SNMP_COMMUNITY from the environment or prompt without echo."""
    community = os.environ.get("SNMP_COMMUNITY")
    if community:
        return community

    try:
        community = getpass.getpass("SNMP read-only community: ")
    except (EOFError, OSError) as exc:
        raise SystemExit(
            "Cannot read the SNMP community. Set SNMP_COMMUNITY locally "
            "or run this script from an interactive terminal."
        ) from exc

    if not community:
        raise SystemExit("The SNMP community cannot be empty.")
    return community

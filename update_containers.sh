#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  cat <<'EOF'
Usage: update_containers.sh [options]

Pull, validate, and tag RHIS container images.

Pulls container images defined in validate_containers_config.yml, verifies
cosign signatures (key-based or keyless with automatic fallback), checks
SBOM and vulnerability attestations, then tags validated images to localhost.

Options:
    -e key=value          Pass extra variables to the playbook. Common vars:

                            skip_verify=true    Skip all signature verification
                            config_file=PATH    Use an alternate config file

    -v, -vv, -vvv        Increase ansible output verbosity
    --help                Show this help message

Configuration:
    Container images, cosign keys, and verification settings are defined in
    validate_containers_config.yml alongside this script.

Examples:
    ./update_containers.sh                        Pull and validate all containers
    ./update_containers.sh -e skip_verify=true    Pull without signature checks
    ./update_containers.sh -vv                    Pull and validate with verbose output
EOF
}

for arg in "$@"; do
  if [[ "$arg" == "--help" || "$arg" == "-h" ]]; then
    usage
    exit 0
  fi
done

ansible-playbook "${SCRIPT_DIR}/validate_containers.yml" "$@"

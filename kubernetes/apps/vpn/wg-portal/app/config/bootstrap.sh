#!/usr/bin/env bash
# postStart: firewall rules, then create or update wg0 and the first peer through the API
# Plain $var: Flux substitutes braced variables
set -euo pipefail

nft -f /app/config/wireguard.nft

api=http://localhost:8888/api/v1/interface
auth="admin@wgportal.local:$WG_PORTAL_CORE_ADMIN_API_TOKEN"

# Wait for the API
for _ in $(seq 60); do
  curl -sfu "$auth" "$api/all" >/dev/null && break
  sleep 2
done

# Private key from wg-portal-secret
interface=$(cat <<JSON
{
  "Identifier": "wg0",
  "DisplayName": "Private access",
  "Mode": "server",
  "PrivateKey": "$WIREGUARD_PRIVATE_KEY",
  "PublicKey": "$(wg pubkey <<<"$WIREGUARD_PRIVATE_KEY")",
  "ListenPort": 51820,
  "Addresses": ["10.44.0.1/24"],
  "PeerDefNetwork": ["10.44.0.0/24"],
  "PeerDefDns": ["10.44.0.1"],
  "PeerDefAllowedIPs": ["10.44.0.0/24", "10.43.0.0/16"],
  "PeerDefEndpoint": "vpn.${CLUSTER_DOMAIN}:51820",
  "PeerDefPersistentKeepalive": 25
}
JSON
)

curl -sfu "$auth" -X PUT --json "$interface" "$api/by-id/wg0" >/dev/null ||
  curl -sfu "$auth" -X POST --json "$interface" "$api/new" >/dev/null

# First peer, for reaching the portal before anyone signs in
# Its private key and client config stay on the device
peer_api=http://localhost:8888/api/v1/peer
peer_key=ac7PGMFlP9mALRs+5wtfZ11UdR65Gjf2Z+iyg6khikQ=
peer=$(cat <<JSON
{
  "Identifier": "$peer_key",
  "InterfaceIdentifier": "wg0",
  "DisplayName": "Bootstrap",
  "PublicKey": "$peer_key",
  "Mode": "client",
  "Addresses": ["10.44.0.2/32"]
}
JSON
)

curl -sfu "$auth" -X PUT --json "$peer" "$peer_api/by-id/$peer_key" >/dev/null ||
  curl -sfu "$auth" -X POST --json "$peer" "$peer_api/new" >/dev/null

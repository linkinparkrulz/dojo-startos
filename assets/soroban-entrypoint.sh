#!/bin/bash
set -ea

source /assets/config.env

# Start Soroban if enabled
echo "[i] Checking Soroban configuration..."
echo "[i] SOROBAN_INSTALL=$SOROBAN_INSTALL"
echo "[i] SOROBAN_ANNOUNCE=$SOROBAN_ANNOUNCE"

echo "[i] Starting Soroban process as soroban user..."
mkdir -p $(dirname $SOROBAN_ONION_FILE)
chown -R soroban:soroban $(dirname $SOROBAN_ONION_FILE)

# Soroban, and the Tor it starts, get only what soroban-restart.sh reads.
# `set -a` above exported everything config.env defines, and this is a
# network-facing process under its own user: an allowlist keeps whatever
# config.env holds now or gains later out of its environment.
soroban_env=(PATH="$PATH" COMMON_BTC_NETWORK="$COMMON_BTC_NETWORK" NET_DOJO_SOROBAN_IPV4="$NET_DOJO_SOROBAN_IPV4")
for name in $(compgen -v SOROBAN_); do
	soroban_env+=("$name=${!name}")
done

exec env -i "${soroban_env[@]}" runuser -u soroban -- /usr/local/bin/soroban-restart.sh

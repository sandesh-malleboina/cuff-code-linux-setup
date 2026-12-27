#!/usr/bin/env bash
# Run after this machine restarts: starts the Cuff Code bridge and re-opens its port to the home network.
# (The firewall rule could not be saved permanently because firewalld on this machine is in a failed
# state and refuses permanent changes, so it has to be re-added after each restart.)
APP="$HOME/cuff-code/app/cuff-code-bridge-2.4.0"
node "$APP/bridge/start.js"
RULE='rule family="ipv4" source address="192.168.0.12/24" port port="8477" protocol="tcp" accept'
if ! sudo firewall-cmd --zone=public --query-rich-rule="$RULE" >/dev/null 2>&1; then
  sudo firewall-cmd --zone=public --add-rich-rule="$RULE" && echo "Port 8477 opened to 192.168.0.12/24."
fi
node "$APP/bridge/start.js" --doctor --fast | tail -4

# Internet route for the watch: Tailscale Funnel passes port 443 of your-machine.your-tailnet.ts.net straight to
# the bridge (192.168.0.13:8477). Tailscale remembers that setting; it only needs its service running.
# To close the internet route: tailscale funnel --tcp=443 off
systemctl is-active --quiet tailscaled || sudo systemctl start tailscaled

# Cuff Code on Linux, reachable from anywhere

Two scripts for running the bridge of [Cuff Code](https://github.com/cmthoman-dev/cuff-code) (an open-source Wear OS app for talking to Claude Code sessions from a watch) on a Linux PC.

| File | What it does |
|---|---|
| `start-bridge.sh` | Starts the bridge, opens its firewall port, and publishes it through Tailscale Funnel so the watch can reach it over LTE with the phone switched off. |
| `pair-watch.sh` | Sends the pairing link to the watch over ADB. The bridge token is read from the bridge's own state folder and never printed. |

The bridge does not start by itself: run `start-bridge.sh` after every restart of the PC.

> Addresses, serial numbers, passwords and keys were replaced with placeholders (for example `192.168.0.10`, `QUEST_SERIAL`, `AA:BB:CC:DD:EE:FF`). Put in your own before running anything.

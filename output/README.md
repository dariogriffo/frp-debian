<div align="center">

# frp

**A fast reverse proxy to expose a local server behind a NAT or firewall to the internet.**

![GitHub Release](https://img.shields.io/github/v/release/fatedier/frp?display_name=tag&color=%23a6a)
![GitHub License](https://img.shields.io/github/license/fatedier/frp)

</div>

## About

frp has two halves. `frps` runs on a server with a public IP address;
`frpc` runs next to a service on a private network, connects out to `frps`
and publishes the proxies it declares: TCP and UDP ports, HTTP and HTTPS
virtual hosts by domain name, and secret STCP/SUDP/XTCP proxies that only
another frpc can reach (XTCP tries a direct peer-to-peer connection first).

Configuration is TOML (YAML and JSON work too; INI is deprecated). Example
configurations are in `/usr/share/doc/frp/examples`, and
`/usr/share/doc/frp/README.Debian` explains the systemd units, which are
installed **disabled**: nothing listens until you write
`/etc/frp/frps.toml` or `/etc/frp/frpc.toml` and run
`sudo systemctl enable --now frps` (or `frpc`).

Shell completions for bash, zsh and fish are installed. Updates come
through apt; frp has no update check and sends no telemetry.

**[Read the documentation](https://github.com/fatedier/frp#readme)**

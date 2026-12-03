# sidekick-gateway

Alpine Linux with Linux's firewall (nftables) and a small name server (dnsmasq), and nothing else. SideKick runs
it in a small VM between its job VMs and the internet: jobs reach the internet through it, and never the Mac, its
local network or each other. SideKick starts it with its own script; the image has no entry point of its own.

Before it was published here, SideKick installed nftables and dnsmasq from Alpine's mirrors each time the
gateway started on a Mac without them, so a slow or unreachable mirror stopped every job. With them in the image,
the gateway needs nothing from the internet to start.

- Base: `alpine:3.22`, pinned by digest, brought up to date with Alpine's fixes when the image is built.
- Added: `nftables`, `dnsmasq`, and what they need.
- Platform: `linux/arm64`, for VMs on Apple silicon.

# Azure DNS — AZ-104 Visual Memory Map Booklet

Seven connected memory maps: one **A3 landscape master architecture map** and six **A4 landscape
component maps**. Each box on the master map names the page that expands it (`p.3`, `p.5` …), and
every detail page header says which master-map boxes it expands.

| Page | Size | Map | Source |
|---|---|---|---|
| 1 | A3 | Master architecture: spine 1 → 5, Azure branches, the five confusions | `d2/01_master_architecture.d2` |
| 2 | A4 | Resolution lifecycle (steps 1–10, recursive vs iterative, TTL, NXDOMAIN) | `d2/02_resolution_lifecycle.d2` |
| 3 | A4 | Azure Public DNS: zone, record sets, alias, registrar / parent delegation | `d2/03_public_dns.d2` |
| 4 | A4 | Azure Private DNS: VNet links, registration vs resolution, peering trap | `d2/04_private_dns.d2` |
| 5 | A4 | Custom + hybrid DNS: inbound lane, outbound lane, custom DNS lane | `d2/05_custom_hybrid_dns.d2` |
| 6 | A4 | Private Endpoint DNS: CNAME → privatelink zone → PE IP → network | `d2/06_private_endpoint_dns.d2` |
| 7 | A4 | Troubleshooting: symptom → check → fix → exam phrasing (8 scenarios) | `d2/07_troubleshooting.d2` |

`d2/_style.d2` holds the shared conventions and is imported by every page (`...@_style`).

## Visual conventions (identical on all pages)

| Colour | Meaning | Connector | Meaning |
|---|---|---|---|
| Blue | DNS infrastructure / public DNS | solid black | DNS query |
| Purple | Private DNS / private resolution | dashed blue | iterative referral / NS delegation |
| Yellow | decision, configuration, hybrid forwarding | green | answer returned |
| Green | successful resolution / expected outcome | thick amber | conditional forwarding |
| Red | error, trap, troubleshooting | dotted purple | configuration relationship (link, zone group) |
| Grey | actors and network components (not DNS) | thick grey | network traffic (not DNS) |
|  |  | dashed red | failure path |

**★ = beyond core AZ-104** (Private Resolver limits/rules, fallback to internet — AZ-700 depth).
Everything without a star is in scope for AZ-104 "Configure Azure DNS" / private endpoints.

## Render on Windows (PowerShell, D2 0.10.0)

```powershell
cd <folder where you unzipped this>
# if scripts are blocked for this session only:
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

.\build.ps1                 # D2 -> svg\*.svg, then Edge/Chrome headless -> PDF
.\build.ps1 -SvgOnly        # only re-render the SVGs
.\build.ps1 -D2 "C:\path\to\d2.exe"   # if d2 is not on PATH
```

What `build.ps1` does:

1. For each `d2\0*.d2`: `d2 --layout=elk --pad=24 d2\<page>.d2 svg\<page>.svg`
   (layout engine and padding are also set inside `_style.d2`, so a plain `d2 in.d2 out.svg` gives the same result).
2. Prints `booklet.html` with headless Edge (falls back to Chrome) to `DNS_AZ104_Memory_Map_Booklet.pdf`.
   `booklet.html` uses CSS named pages, so page 1 prints A3 landscape and pages 2–7 A4 landscape in one PDF.

Render a single page while editing (live preview in the browser):

```powershell
d2 --watch d2\04_private_dns.d2 svg\04_private_dns.svg
```

Manual PDF alternative: open `booklet.html` in Edge → Print → *Save as PDF*, Margins **None**,
**Background graphics** on. Do not choose "Fit to page"; the page sizes come from the file.

## Why the pages can no longer run off the paper

* Every diagram is a fixed D2 **grid** (`grid-rows` / `grid-columns`) with explicit box sizes, so the
  layout is deterministic and every connector joins neighbouring cells (no long connectors across nodes).
* In `booklet.html` each SVG sits in a frame inside the printable margins and is scaled with
  `object-fit: contain`, so it is always fully visible regardless of its pixel size.
* If you add text and a box overflows, widen that box (`width:`) or add a line break — do not lower the
  font size. With the shipped text, the validator found no overflowing box.

## Editing tips

* Change wording inside the quoted labels; `\n` is a line break.
* Keep a page's boxes the same width per column so the grid stays aligned.
* Reserved word: do not name a class `link` (D2 keyword) — the configuration connector class is `assoc`.

## Sources checked (Microsoft Learn, November 2026)

* Private DNS autoregistration — VMs only, primary NIC only, no PTR, one registration zone per VNet.
* Virtual network links — registration vs resolution links, one link per zone/VNet pair.
* Private DNS FAQ — resolution depends on the VNet link, not on peering; custom DNS takes precedence.
* DNS Private Resolver overview — inbound/outbound purpose, dedicated delegated subnets (/28–/24),
  rulesets linked to VNets, longest-suffix match, same-region VNet.
* Private endpoint DNS values + DNS integration — privatelink zone names, CNAME chain, zone group,
  on-prem forwarders target the public zone name.
* Fallback to internet — only for Private Link zones; default is NXDOMAIN.
* Name resolution for VMs — Azure-provided DNS scope, custom DNS forwarding to 168.63.129.16,
  NIC setting overrides VNet, renew DHCP lease after changes.
* What is 168.63.129.16 · Delegate a domain to Azure DNS · Alias records overview.

See `VALIDATION.md` for the automated layout checks and the manual inspection record.

# Validation report

Generated 2026-11-30 in the build environment (Linux, D2 WASM build via npm @terrastruct/d2 0.2.0, Chrome headless print).

## Automated geometry and print checks

```
== 01_master_architecture  viewBox 0 0 2660 1615  min font 19px  shapes 24  connectors 17
  ✓ no label overflow, overlaps, node crossings or connector crossings
== 02_resolution_lifecycle  viewBox 0 0 1830 1060  min font 20px  shapes 12  connectors 10
  ✓ no label overflow, overlaps, node crossings or connector crossings
== 03_public_dns  viewBox 0 0 1880 1040  min font 20px  shapes 12  connectors 9
  ✓ no label overflow, overlaps, node crossings or connector crossings
== 04_private_dns  viewBox 0 0 1930 1121  min font 20px  shapes 15  connectors 7
  ✓ no label overflow, overlaps, node crossings or connector crossings
== 05_custom_hybrid_dns  viewBox 0 0 1950 1224  min font 20px  shapes 24  connectors 12
  ✓ no label overflow, overlaps, node crossings or connector crossings
== 06_private_endpoint_dns  viewBox 0 0 1881 1061  min font 20px  shapes 12  connectors 8
  ✓ no label overflow, overlaps, node crossings or connector crossings
== 07_troubleshooting  viewBox 0 0 1710 1002  min font 19px  shapes 36  connectors 16
  ✓ no label overflow, overlaps, node crossings or connector crossings
== PRINT LAYOUT
page 1: 420.0 x 297.0 mm; diagram 400 x 243 mm; diagram distance to paper edge (mm) {"left":10,"top":31.1,"right":10,"bottom":23.1}; smallest diagram text 8.1 pt
page 2: 297.0 x 210.0 mm; diagram 281 x 163 mm; diagram distance to paper edge (mm) {"left":8,"top":26.6,"right":8,"bottom":20.6}; smallest diagram text 8.71 pt
page 3: 297.0 x 210.0 mm; diagram 281 x 155 mm; diagram distance to paper edge (mm) {"left":8,"top":30.3,"right":8,"bottom":24.3}; smallest diagram text 8.47 pt
page 4: 297.0 x 210.0 mm; diagram 281 x 163 mm; diagram distance to paper edge (mm) {"left":8,"top":26.4,"right":8,"bottom":20.4}; smallest diagram text 8.25 pt
page 5: 297.0 x 210.0 mm; diagram 271 x 170 mm; diagram distance to paper edge (mm) {"left":13.1,"top":23,"right":13.1,"bottom":17}; smallest diagram text 7.87 pt
page 6: 297.0 x 210.0 mm; diagram 281 x 159 mm; diagram distance to paper edge (mm) {"left":8,"top":28.7,"right":8,"bottom":22.7}; smallest diagram text 8.47 pt
page 7: 297.0 x 210.0 mm; diagram 281 x 165 mm; diagram distance to paper edge (mm) {"left":8,"top":25.7,"right":8,"bottom":19.7}; smallest diagram text 8.85 pt
TOTAL ISSUES: 0
```

What the checks test, per diagram:
- every node label fits inside its box (diamond labels inside the diamond outline);
- no edge label sits on a node, no two labels overlap;
- no connector passes through a node it does not connect, or over another node's label;
- no two connectors cross; every connector has an arrowhead.

Per printed page: every element sits inside the paper, nothing is clipped in header/footer,
the diagram's distance to each paper edge, and the smallest diagram text in points
(target ≥ 7 pt; actual minimum 7.9 pt, body text 8.5–11 pt).

## PDF facts (pdfinfo / pdffonts)

- 7 pages: page 1 = 420 × 297 mm (A3 landscape), pages 2–7 = 297 × 210 mm (A4 landscape).
- All fonts embedded; diagrams are vectors (SVG), not bitmaps.

## Visual inspection

Every page was rasterised and inspected by eye, plus zoomed crops of the densest areas
(master-map Private Resolver cell, page 2 iterative loop). Arrow directions were checked
against the intended relationships:

| Page | Relationships verified |
|---|---|
| 1 | client → resolver setting → Azure DNS; Azure DNS ⇄ linked zones; Azure DNS → outbound → on-prem; on-prem → inbound → Azure DNS; Azure DNS → hierarchy → Azure public zone → Azure DNS; registrar → Azure public zone (NS); answer → connect → network path |
| 2 | resolver ⇄ root / TLD are referrals (dashed), resolver → authoritative query, authoritative → resolver cache → client |
| 3 | registrar → parent zone → Azure zone (delegation), resolver ⇄ TLD referral, resolver ⇄ Azure zone answer, zone → child delegation |
| 4 | VM → zone (auto-registration), zone ⇄ VM in resolution-linked VNet, peering shown as network only, unlinked VNet fails |
| 5 | lane 1 flows into Azure (inbound), lane 2 flows out of Azure (outbound + ruleset), lane 3 custom DNS forwards to 168.63.129.16 |
| 6 | FQDN → public CNAME → privatelink zone → PE IP; "no" branch → public IP; zone group → zone; app → PE is network traffic |
| 7 | symptom → check → fix in every row |

## Not validated here

- Rendering with the native **D2 0.10.0 CLI on Windows**: not available in this environment.
  The sources use only long-standing D2 syntax (classes, spread import, grid layout, label.near),
  and grid layouts are placed by D2's grid engine rather than the layout engine, so output
  should match closely. If a label wraps differently on your machine, widen that box's `width`.
- Printing from Edge on Windows: `build.ps1` uses the same Chromium print path as the build here.

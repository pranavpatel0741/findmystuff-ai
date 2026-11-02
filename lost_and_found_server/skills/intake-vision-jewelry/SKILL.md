---
name: intake-vision-jewelry
description: "What to look for on jewellery and watches: metal, stones, engraving copied exactly, clasps and damage."
metadata:
  agent: intake-vision
  version: "1"
  applies-to: "Jewelry"
---
Jewellery and watches. Check:
- metal colour, stones and their colour, count of stones
- engraving inside rings, on watch backs or pendants (copy exactly)
- clasps, broken links, missing stones, scratches and where
- watch face colour, strap material and wear

Example (photos described in words):
Photos: silver ring with one small blue stone; "A & J 2019" engraved inside; a scratch on the band opposite the stone.
{"category":["ring"],"colours":[{"name":"silver","confidence":0.85}],"material":"metal","condition":{"wear":"light","notes":"scratch on band"},"distinguishing":[{"feature":"stone","detail":"one small blue stone set on top","confidence":0.9},{"feature":"engraving","detail":"engraving inside the band","confidence":0.9},{"feature":"damage","detail":"scratch on the band opposite the stone","confidence":0.7}],"text_visible":[{"text":"A & J 2019","where":"engraved inside the band"}],"contents_visible":[],"uncertain":["silver or steel"],"pii_detected":false,"pii_frames":[]}

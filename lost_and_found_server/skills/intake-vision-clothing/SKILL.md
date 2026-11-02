---
name: intake-vision-clothing
description: "What to look for on clothing, hats, scarves and gloves: labels, stains and repairs by location, prints and embroidery."
metadata:
  agent: intake-vision
  version: "1"
  applies-to: "Clothing"
---
Clothing, hats, scarves, gloves. Check:
- size and care labels you can read
- stains, holes, pilling, repairs and where
- prints, logos, embroidery and where they sit
- items in pockets if visible

Example (photos described in words):
Photos: grey hoodie, size M label at the neck, white paint stain on the right cuff, embroidered university logo on the chest.
{"category":["hoodie"],"colours":[{"name":"grey","confidence":0.9}],"material":"cotton","condition":{"wear":"moderate","notes":"paint stain on cuff"},"distinguishing":[{"feature":"stain","detail":"white paint stain on the right cuff","confidence":0.9},{"feature":"embroidery","detail":"embroidered university logo on the chest","confidence":0.85}],"text_visible":[{"text":"M","where":"size label at the neck"}],"contents_visible":[],"uncertain":[],"pii_detected":false,"pii_frames":[]}

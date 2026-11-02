---
name: intake-vision-bags
description: "What to look for on bags and backpacks: pulls, charms, stickers, wear by strap or panel, labels without copying names."
metadata:
  agent: intake-vision
  version: "1"
  applies-to: "Bag/Backpack"
---
Bags and backpacks. Check:
- zip pulls, keychains and charms, and which zip they hang from
- stickers, patches, pins: what they show and which panel they are on
- fraying, holes, stains, repairs: which strap, corner or panel
- name tags or luggage labels (do not copy any name or address)
- what is visible through open pockets

Example (photos described in words):
Photos: navy backpack; faded concert sticker low on the back panel; left strap frayed near the buckle; "NF" on the zip pull.
{"category":["backpack"],"colours":[{"name":"navy","confidence":0.9}],"brand":{"value":"The North Face","confidence":0.6,"visible_where":"NF on zip pull"},"material":"nylon","condition":{"wear":"moderate","notes":"fraying left strap"},"distinguishing":[{"feature":"sticker","detail":"faded concert sticker, lower back panel","confidence":0.9},{"feature":"damage","detail":"left strap frayed near the buckle","confidence":0.8}],"text_visible":[{"text":"NF","where":"zip pull"}],"contents_visible":[],"uncertain":[],"pii_detected":false,"pii_frames":[]}

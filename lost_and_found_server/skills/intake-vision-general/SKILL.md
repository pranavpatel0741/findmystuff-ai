---
name: intake-vision-general
description: "What to look for on anything else (bottles, umbrellas, books, lanyards, sports gear), and that a plain item has no distinguishing features."
metadata:
  agent: intake-vision
  version: "1"
  applies-to: "Other"
---
Anything else: bottles, umbrellas, books, lanyards, sports gear. Check:
- the kind of item, its main colour and material
- stickers, labels, engravings, writing: what and where
- damage, wear, repairs: what and where
- straps, charms, covers or other attachments
- a plain item has no distinguishing features: return [] rather than
  invent one

Example (photos described in words):
Photos: plain black folding umbrella, closed, no marks.
{"category":["umbrella"],"colours":[{"name":"black","confidence":0.95}],"material":"polyester","condition":{"wear":"light","notes":""},"distinguishing":[],"text_visible":[],"contents_visible":[],"uncertain":["whether the handle is wood or plastic"],"pii_detected":false,"pii_frames":[]}

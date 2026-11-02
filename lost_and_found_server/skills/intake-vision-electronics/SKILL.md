---
name: intake-vision-electronics
description: "What to look for on phones, laptops, headphones and chargers: cases, cracks, engraving, exact model text."
metadata:
  agent: intake-vision
  version: "1"
  applies-to: "Electronics, Phone"
---
Phones, laptops, headphones, chargers. Check:
- case or skin: colour, pattern, cracks, stickers on it
- screen cracks and where they run; dents on corners
- engraving, asset tags, serial or model text you can read exactly
- lock-screen wallpaper only as "has a photo wallpaper" (no people's faces)
- cables, adapters or accessories attached

Example (photos described in words):
Photos: black phone in a clear case cracked at the lower-right corner; a cat sticker inside the case on the back; "iPhone" printed on the back.
{"category":["phone"],"colours":[{"name":"black","confidence":0.9}],"brand":{"value":"Apple","confidence":0.8,"visible_where":"logo and iPhone text on back"},"material":"glass","condition":{"wear":"moderate","notes":"case cracked"},"distinguishing":[{"feature":"damage","detail":"clear case cracked at the lower-right corner","confidence":0.9},{"feature":"sticker","detail":"cat sticker inside the case, on the back","confidence":0.85}],"text_visible":[{"text":"iPhone","where":"back, lower centre"}],"contents_visible":[],"uncertain":["model generation"],"pii_detected":false,"pii_frames":[]}

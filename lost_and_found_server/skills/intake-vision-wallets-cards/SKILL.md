---
name: intake-vision-wallets-cards
description: "What to look for on wallets, purses, card holders and documents, without ever copying card numbers, names or ID numbers."
metadata:
  agent: intake-vision
  version: "1"
  applies-to: "Wallet/Purse, Documents"
---
Wallets, purses, card holders, documents. Check:
- material wear, peeling, stitching coming loose, and where
- clasp, zip or snap type and condition
- visible cards only as "a blue bank card"; never copy card numbers,
  names or ID numbers (set pii_detected instead)
- receipts, tickets or loyalty cards visible from outside

Example (photos described in words):
Photos: brown leather bifold, stitching loose along the top edge, a blue bank card in the front slot; frame 1 shows a student ID with a name.
{"category":["wallet"],"colours":[{"name":"brown","confidence":0.9}],"material":"leather","condition":{"wear":"heavy","notes":"stitching loose on top edge"},"distinguishing":[{"feature":"damage","detail":"stitching coming loose along the top edge","confidence":0.85},{"feature":"card","detail":"a blue bank card in the front slot","confidence":0.7}],"text_visible":[],"contents_visible":["a blue bank card"],"uncertain":[],"pii_detected":true,"pii_frames":[1]}

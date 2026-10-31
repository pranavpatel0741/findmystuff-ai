/// Category checklists for intake-vision. Only the one matching the finder's
/// category tap goes into the prompt, so the model reads one short list
/// instead of every category's.
const intakeVisionSkills = <String, String>{
  'bags': '''
Bags and backpacks. Check:
- zip pulls, keychains and charms, and which zip they hang from
- stickers, patches, pins: what they show and which panel they are on
- fraying, holes, stains, repairs: which strap, corner or panel
- name tags or luggage labels (do not copy any name or address)
- what is visible through open pockets''',
  'electronics': '''
Phones, laptops, headphones, chargers. Check:
- case or skin: colour, pattern, cracks, stickers on it
- screen cracks and where they run; dents on corners
- engraving, asset tags, serial or model text you can read exactly
- lock-screen wallpaper only as "has a photo wallpaper" (no people's faces)
- cables, adapters or accessories attached''',
  'wallets_cards': '''
Wallets, purses, card holders, documents. Check:
- material wear, peeling, stitching coming loose, and where
- clasp, zip or snap type and condition
- visible card colours or bank designs only as "a blue bank card"; never
  copy card numbers, names or ID numbers (set pii_detected instead)
- receipts, tickets or loyalty cards visible from outside''',
  'keys': '''
Keys and key rings. Check:
- number of keys, their colours and head shapes
- key fobs, car remotes, tags, bottle openers, charms
- coloured key covers or rubber caps
- engraved or stamped numbers on keys or tags (copy exactly)''',
  'jewelry': '''
Jewellery and watches. Check:
- metal colour, stones and their colour, count of stones
- engraving inside rings, on watch backs or pendants (copy exactly)
- clasps, broken links, missing stones, scratches and where
- watch face colour, strap material and wear''',
  'clothing': '''
Clothing, hats, scarves, gloves. Check:
- size and care labels you can read
- stains, holes, pilling, repairs and where
- prints, logos, embroidery and where they sit
- items in pockets if visible''',
};

/// Maps the finder's category tap to a checklist. Unknown or "Other"
/// categories get no checklist, only the general rules.
String? skillFor(String category) => switch (category) {
  'Bag/Backpack' => intakeVisionSkills['bags'],
  'Electronics' || 'Phone' => intakeVisionSkills['electronics'],
  'Wallet/Purse' || 'Documents' => intakeVisionSkills['wallets_cards'],
  'Keys' => intakeVisionSkills['keys'],
  'Jewelry' => intakeVisionSkills['jewelry'],
  'Clothing' => intakeVisionSkills['clothing'],
  _ => null,
};

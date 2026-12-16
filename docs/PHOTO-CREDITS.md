# Photo credits

The demo's found items use the developer's own phone photos, except two items
whose photos come from Wikimedia Commons. Those photos are not in this
repository: `deploy/azure/commons-photos.sh` fetches them by name and
checks each against its sha1. The app gives the same credits on its own
Photo credits page (`#/photo-credits`, linked from every public page's
footer); `lost_and_found_flutter/test/photo_credits_test.dart` keeps the
two lists equal.

| Demo item | Photo (Wikimedia Commons) | Author | Licence |
|---|---|---|---|
| Umbrella, Snell Library desk | [Folding umbrella 01](https://commons.wikimedia.org/wiki/File:Folding_umbrella_01.jpg) | Kritzolina | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| | [Folding umbrella 02](https://commons.wikimedia.org/wiki/File:Folding_umbrella_02.jpg) | Kritzolina | CC BY-SA 4.0 |
| | [Folding umbrella 03](https://commons.wikimedia.org/wiki/File:Folding_umbrella_03.jpg) | Kritzolina | CC BY-SA 4.0 |
| | [Folding umbrella 04](https://commons.wikimedia.org/wiki/File:Folding_umbrella_04.jpg) | Kritzolina | CC BY-SA 4.0 |
| Scientific calculator, Curry Student Center desk | [Poundland £1 scientific calculator (front)](https://commons.wikimedia.org/wiki/File:Poundland_%C2%A31_scientific_calculator_(front).jpg) | Multicherry | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| | [Poundland £1 scientific calculator (rear)](https://commons.wikimedia.org/wiki/File:Poundland_%C2%A31_scientific_calculator_(rear).jpg) | Multicherry | CC BY-SA 4.0 |
| | [Poundland £1 scientific calculator (cover in place)](https://commons.wikimedia.org/wiki/File:Poundland_%C2%A31_scientific_calculator_(cover_in_place).jpg) | Multicherry | CC BY-SA 4.0 |

**Changes made.** Each photo is scaled down to at most 1600 px with its
metadata removed (`deploy/azure/demo-photos.sh`). The app then makes the
only public copy of an item: smaller, blurred and stripped of metadata.
Those changed copies, as shown in the demo, are shared under the same
licence, CC BY-SA 4.0.

The item descriptions in the demo (where each was found, the finder's
note) are made up for the demo; the photos show real objects, not items
anyone lost on a campus.

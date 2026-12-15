// The demo data, shared by bin/seed_demo.dart (which puts it on a demo)
// and bin/check_demo.dart (which checks it is there): the three desks,
// the found items each one logs, and the students' reports, each in
// the words the student filed it with.

typedef DemoItem = ({
  String key,
  String desk,
  String category,
  String location,
  String note,
});

const marinoDesk = 'marino.desk@findmystuff.test';
const snellDesk = 'snell.desk@findmystuff.test';
const curryDesk = 'curry.desk@findmystuff.test';

/// [key] is the photo folder's name.
const demoItems = <DemoItem>[
  (
    key: 'smartwatch',
    desk: marinoDesk,
    category: 'Electronics',
    location: 'Weight room, on a bench by the squat racks',
    note: 'A gym member found it on the bench after the evening rush.',
  ),
  (
    key: 'steel-watch',
    desk: marinoDesk,
    category: 'Jewelry',
    location: 'Locker room, on the shelf by the sinks',
    note: 'The cleaning staff found it at closing time.',
  ),
  (
    key: 'laptop-sleeve',
    desk: marinoDesk,
    category: 'Bag/Backpack',
    location: 'Second-floor lounge, under a table',
    note: 'A student handed it in at the front desk.',
  ),
  (
    key: 'wallet',
    desk: marinoDesk,
    category: 'Wallet/Purse',
    location: 'Front entrance, on the floor by the turnstiles',
    note: 'Picked up by the turnstiles during the lunchtime rush.',
  ),
  (
    key: 'airpods',
    desk: snellDesk,
    category: 'Electronics',
    location: 'Third-floor quiet study, a carrel by the windows',
    note: 'Left open on the carrel; a librarian brought it down.',
  ),
  (
    key: 'bottle',
    desk: curryDesk,
    category: 'Other',
    location: 'Food court, on a table by the windows',
    note: 'Left on a table after the lunch rush; a student brought it over.',
  ),
  // The two below are Wikimedia Commons photos, CC BY-SA 4.0
  // (docs/PHOTO-CREDITS.md), fetched by deploy/azure/commons-photos.sh.
  (
    key: 'umbrella',
    desk: snellDesk,
    category: 'Other',
    location: 'Main entrance, in the umbrella stand by the doors',
    note: 'Still in the stand at closing time after a rainy afternoon.',
  ),
  (
    key: 'calculator',
    desk: curryDesk,
    category: 'Electronics',
    location: 'Second-floor study lounge, under a table',
    note: 'Found after an evening exam-review session, with its cover on.',
  ),
];

const watchReport =
    'I lost my silver chronograph watch with a metal strap and a black '
    'bezel, in the Marino Center locker room.';
const smartwatchReport =
    'I lost my black smartwatch with a black sport band at the Marino '
    'Center, probably in the weight room.';

const claimantReport =
    'I lost my silver Casio Edifice watch with a metal strap, in the '
    'Marino Center locker room.';
const seekerReport =
    'I lost my brown Puma wallet by the front entrance turnstiles at the '
    'Marino Center.';

/// Each demo desk account's desk, named as in deploy/azure/demo.example.env.
const deskNames = {
  marinoDesk: 'Marino Center front desk',
  snellDesk: 'Snell Library desk',
  curryDesk: 'Curry Student Center desk',
};

/// The seeder's students (its defaults): the one who reports the watches
/// and claims the smartwatch, and, with --students, the video's claimant
/// and seeker.
const reportingStudent = 'sam@findmystuff.test';
const claimantStudent = 'priya@findmystuff.test';
const seekerStudent = 'alex@findmystuff.test';

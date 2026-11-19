import 'package:lost_and_found_server/src/services/inventory.dart';
import 'package:test/test.dart';

void main() {
  bool finds(String query, List<String> recorded) =>
      hasEveryWord(searchWords(query), recorded);

  const wallet = [
    '#12',
    'Wallet',
    'black',
    'Snell Library',
    'bin B3',
    'leather, two keys on a ring',
  ];

  test('every word typed must be in the record', () {
    expect(finds('wallet', wallet), isTrue);
    expect(finds('black wallet', wallet), isTrue);
    expect(finds('brown wallet', wallet), isFalse);
    expect(finds('backpack', wallet), isFalse);
  });

  test('case and plurals do not matter', () {
    expect(finds('KEYS', wallet), isTrue);
    expect(finds('wallets', wallet), isTrue);
    expect(finds('glasses', ['reading glass case']), isTrue);
    expect(finds('watch', ['two watches']), isTrue);
    expect(finds('shoes', ['brown shoe']), isTrue);
    expect(finds('glass', ['grass']), isFalse);
  });

  test('an item number or a bin finds it', () {
    expect(finds('#12', wallet), isTrue);
    expect(finds('12', wallet), isTrue);
    expect(finds('#13', wallet), isFalse);
    expect(finds('b3', wallet), isTrue);
  });

  test('the words around the item are not needed', () {
    expect(finds('I lost my black wallet', wallet), isTrue);
    expect(searchWords('my keys and a wallet'), ['key', 'wallet']);
  });

  test('a search with no words finds nothing', () {
    expect(finds('', wallet), isFalse);
    expect(finds('my', wallet), isFalse);
    expect(finds('!!', wallet), isFalse);
  });

  test('whole words only, not parts of them', () {
    expect(finds('key', ['keyboard']), isFalse);
    expect(finds('card', ['cardigan']), isFalse);
  });

  test('an item number asks for that item, not ones like it', () {
    expect(isItemNumber('#12'), isTrue);
    expect(isItemNumber(' 12 '), isTrue);
    expect(isItemNumber('b3'), isFalse);
    expect(isItemNumber('12 keys'), isFalse);
    expect(isItemNumber(''), isFalse);
  });
}

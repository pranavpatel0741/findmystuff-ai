import 'package:lost_and_found_server/src/services/desks.dart';
import 'package:test/test.dart';

void main() {
  test('desks and their staff are read from the setting', () {
    expect(
      desksFrom(
        ' Marino Center  front desk = A@Uni.edu, b@uni.edu\n'
        'Snell Library desk=c@uni.edu  d@uni.edu;',
      ),
      {
        'Marino Center front desk': {'a@uni.edu', 'b@uni.edu'},
        'Snell Library desk': {'c@uni.edu', 'd@uni.edu'},
      },
    );
  });

  test('someone listed at two desks works at the first', () {
    expect(desksFrom('Marino = a@uni.edu; Snell = a@uni.edu, b@uni.edu'), {
      'Marino': {'a@uni.edu'},
      'Snell': {'b@uni.edu'},
    });
  });

  test('a desk with nobody yet, and lines that are not desks', () {
    expect(desksFrom('Curry =; just some words; = x@uni.edu'), {
      'Curry': <String>{},
    });
    expect(desksFrom(null), isEmpty);
    expect(desksFrom(''), isEmpty);
  });
}

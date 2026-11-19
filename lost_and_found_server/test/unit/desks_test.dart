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

  test('where each desk is and when it is open', () {
    const raw =
        'Marino Center front desk | Marino Center, 1st floor | 6am to 11pm '
        '= a@uni.edu; Snell Library desk |  Snell, ground floor = b@uni.edu; '
        'Curry = c@uni.edu; Marino Center front desk | elsewhere = d@uni.edu';
    expect(desksFrom(raw), {
      'Marino Center front desk': {'a@uni.edu', 'd@uni.edu'},
      'Snell Library desk': {'b@uni.edu'},
      'Curry': {'c@uni.edu'},
    });
    expect(deskPlacesFrom(raw), {
      'Marino Center front desk': (
        location: 'Marino Center, 1st floor',
        hours: '6am to 11pm',
      ),
      'Snell Library desk': (location: 'Snell, ground floor', hours: null),
      'Curry': (location: null, hours: null),
    });
  });
}

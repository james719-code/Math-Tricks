import 'util.dart';

class Problem {
  const Problem(this.q, this.ans, this.steps);
  final String q;
  final num ans;
  final List<String> steps;
}

class Trick {
  const Trick(this.cat, this.id, this.name, this.rule, this.gen);
  final String cat;
  final String id;
  final String name;
  final String rule;
  final Problem Function() gen;
}

const mulCat = 'Multiplication';
const divCat = 'Division';
const sqCat = 'Squares';
const prCat = 'Powers and roots';
const pcCat = 'Percentages';
const asCat = 'Add and subtract';

/// Short labels for compact UI (chips, tiles).
const catShort = {
  mulCat: 'Multiply',
  divCat: 'Divide',
  sqCat: 'Squares',
  prCat: 'Powers',
  pcCat: 'Percent',
  asCat: 'Add & sub',
};

/// One glyph per category for badges and tiles.
const catGlyph = {mulCat: '×', divCat: '÷', sqCat: 'x²', prCat: '√', pcCat: '%', asCat: '±'};

String _numId(num n) => n.toString().replaceAll('.', '_');
String _numName(num n) => fmt(n);

final List<Trick> tricks = _build();
final List<String> categories = tricks.map((t) => t.cat).toSet().toList();

Trick trickById(String id) => tricks.firstWhere((t) => t.id == id, orElse: () => tricks.first);

List<Trick> tricksIn(String cat) => tricks.where((t) => t.cat == cat).toList();

List<Trick> _build() {
  final t = <Trick>[];
  void add(String cat, String id, String name, String rule, Problem Function() gen) =>
      t.add(Trick(cat, id, name, rule, gen));

  void mul(num n0, String rule, int lo, int hi, List<String> Function(int n, num a) steps, [int Function()? mk]) {
    add(mulCat, 'x${_numId(n0)}', 'Multiply by ${_numName(n0)}', rule, () {
      final n = mk != null ? mk() : r(lo, hi);
      final ans = round6(n * n0);
      return Problem('$n × ${_numName(n0)}', ans, steps(n, ans));
    });
  }

  void dv(num n0, String rule, int Function() mk, List<String> Function(int n, num a) steps) {
    add(divCat, 'd${_numId(n0)}', 'Divide by ${_numName(n0)}', rule, () {
      final n = mk();
      final ans = round6(n / n0);
      return Problem('$n ÷ ${_numName(n0)}', ans, steps(n, ans));
    });
  }

  int q4() => rng.nextDouble() < .7 ? 4 * r(3, 40) : r(10, 99);
  final f = fmt;

  // ---------- multiplication ----------
  mul(2, 'Double each place value separately, then add the pieces.', 0, 0, (n, a) {
    final parts = [n ~/ 100 * 100, n % 100 ~/ 10 * 10, n % 10].where((p) => p != 0).toList();
    return ['Split: $n = ${parts.join(' + ')}', 'Double each: ${parts.map((p) => 2 * p).join(' + ')}', '= ${f(a)}'];
  }, () => nz(26, 499));
  mul(
    3,
    'Double the number, then add it once more.',
    14,
    199,
    (n, a) => ['$n × 2 = ${2 * n}', '${2 * n} + $n = ${f(a)}'],
  );
  mul(4, 'Double it, then double again.', 13, 299, (n, a) => ['Double: ${2 * n}', 'Double again: ${f(a)}']);
  mul(
    5,
    'Times 5 is half of times 10. Halve the number, then add a zero.',
    14,
    998,
    (n, a) => ['Halve $n: ${f(n / 2)}', '× 10 = ${f(a)}'],
  );
  mul(
    6,
    'Times 5 (half of times 10), then add the number once.',
    12,
    199,
    (n, a) => ['$n × 5 = ${5 * n} (half of ${10 * n})', '${5 * n} + $n = ${f(a)}'],
  );
  mul(
    7,
    'Times 5 plus times 2.',
    12,
    99,
    (n, a) => ['$n × 5 = ${5 * n}', '$n × 2 = ${2 * n}', '${5 * n} + ${2 * n} = ${f(a)}'],
  );
  mul(8, 'Double three times.', 12, 199, (n, a) => ['Double: ${2 * n}', 'Double: ${4 * n}', 'Double: ${f(a)}']);
  mul(9, 'Times 10, minus the number once.', 13, 199, (n, a) => ['$n × 10 = ${10 * n}', '${10 * n} − $n = ${f(a)}']);
  add(
    mulCat,
    'x11',
    'Multiply by 11',
    'Split the two digits apart and drop their sum in the middle. Carry if the sum is 10 or more.',
    () {
      final a = r(12, 99), tt = a ~/ 10, u = a % 10, s = tt + u, ans = a * 11;
      return Problem('$a × 11', ans, [
        'Split $a into $tt _ $u',
        'Add the digits: $tt + $u = $s',
        s < 10
            ? 'Put $s in the middle: $tt$s$u'
            : '$s is two digits: keep ${s % 10} in the middle, carry 1 to make ${tt + 1}',
        '= $ans',
      ]);
    },
  );
  List<String> tensPlus(int k, int n, num a) => [
    '$n × 10 = ${10 * n}',
    '$n × $k = ${k * n}',
    '${10 * n} + ${k * n} = ${f(a)}',
  ];
  for (final k in [2, 3, 4]) {
    mul(10 + k, 'Times 10, plus times $k.', 11, 99, (n, a) => tensPlus(k, n, a));
  }
  mul(
    15,
    'Times 10, then add half of that again.',
    6,
    80,
    (n, a) => ['$n × 10 = ${10 * n}', 'Half of ${10 * n} is ${5 * n}', '${10 * n} + ${5 * n} = ${f(a)}'],
  );
  for (final k in [6, 7]) {
    mul(10 + k, 'Times 10, plus times $k.', 11, 99, (n, a) => tensPlus(k, n, a));
  }
  mul(
    18,
    'Times 20, minus times 2.',
    11,
    99,
    (n, a) => ['$n × 20 = ${20 * n} (double, add a zero)', '$n × 2 = ${2 * n}', '${20 * n} − ${2 * n} = ${f(a)}'],
  );
  mul(
    19,
    'Times 20, minus the number once.',
    11,
    99,
    (n, a) => ['$n × 20 = ${20 * n} (double, add a zero)', '${20 * n} − $n = ${f(a)}'],
  );
  mul(20, 'Double it, then add a zero.', 12, 499, (n, a) => ['Double $n: ${2 * n}', 'Add a zero: ${f(a)}']);
  add(
    mulCat,
    'x25',
    'Multiply by 25',
    '25 is a quarter of 100. Divide by 4, then multiply by 100. Each leftover is worth 25.',
    () {
      int n;
      if (rng.nextDouble() < .7) {
        n = 4 * r(3, 40);
      } else {
        do {
          n = r(5, 99);
        } while (n % 4 == 0);
      }
      final q = n ~/ 4, m = n % 4, ans = n * 25;
      final st = [m != 0 ? '$n ÷ 4 = $q remainder $m' : '$n ÷ 4 = $q', '$q × 100 = ${q * 100}'];
      if (m != 0) {
        st.addAll(['Each leftover is 25: $m × 25 = ${m * 25}', '${q * 100} + ${m * 25} = $ans']);
      } else {
        st.add('= $ans');
      }
      return Problem('$n × 25', ans, st);
    },
  );
  mul(50, 'Halve it, then multiply by 100.', 12, 198, (n, a) => ['Half of $n = ${f(n / 2)}', '× 100 = ${f(a)}']);
  mul(
    75,
    'Times 100, minus a quarter of that.',
    0,
    0,
    (n, a) => ['$n × 100 = ${100 * n}', 'A quarter of that is ${25 * n}', '${100 * n} − ${25 * n} = ${f(a)}'],
    () => 4 * r(2, 30),
  );
  mul(
    99,
    'Times 100, minus the number once.',
    12,
    99,
    (n, a) => ['$n × 100 = ${100 * n}', '${100 * n} − $n = ${f(a)}'],
  );
  mul(
    125,
    '125 is an eighth of 1000. Halve three times, then multiply by 1000.',
    0,
    0,
    (n, a) => ['$n ÷ 8 = ${f(n / 8)} (halve three times)', '× 1000 = ${f(a)}'],
    () => rng.nextDouble() < .75 ? 8 * r(2, 30) : r(10, 99),
  );
  mul(
    250,
    '250 is a quarter of 1000. Halve twice, then multiply by 1000.',
    0,
    0,
    (n, a) => ['$n ÷ 4 = ${f(n / 4)}', '× 1000 = ${f(a)}'],
    q4,
  );
  mul(500, 'Halve it, then multiply by 1000.', 12, 198, (n, a) => ['Half of $n = ${f(n / 2)}', '× 1000 = ${f(a)}']);
  mul(
    750,
    'Times 1000, minus a quarter of that.',
    0,
    0,
    (n, a) => ['$n × 1000 = ${1000 * n}', 'A quarter of that is ${250 * n}', '${1000 * n} − ${250 * n} = ${f(a)}'],
    () => 4 * r(2, 25),
  );
  mul(
    999,
    'Times 1000, minus the number once.',
    12,
    999,
    (n, a) => ['$n × 1000 = ${1000 * n}', '${1000 * n} − $n = ${f(a)}'],
  );
  mul(0.2, 'Times 0.2 is double, then divide by 10.', 12, 499, (n, a) => ['Double $n: ${2 * n}', '÷ 10 = ${f(a)}']);
  mul(0.25, 'Times 0.25 is a quarter: halve twice.', 12, 400, (n, a) => ['Half: ${f(n / 2)}', 'Half again: ${f(a)}']);
  mul(0.5, 'Times 0.5 is just half.', 13, 499, (n, a) => ['Half of $n = ${f(a)}']);
  add(
    mulCat,
    'teens',
    'Multiply numbers 11–19',
    'Add the units of one to the other number, times 10, then add units × units.',
    () {
      final a = r(11, 19), b = r(11, 19), s = a + b % 10, ans = a * b;
      return Problem('$a × $b', ans, [
        '$a + ${b % 10} = $s',
        '× 10 = ${s * 10}',
        'Units × units: ${a % 10} × ${b % 10} = ${(a % 10) * (b % 10)}',
        '${s * 10} + ${(a % 10) * (b % 10)} = $ans',
      ]);
    },
  );
  add(
    mulCat,
    'end1',
    'Two numbers ending in 1',
    'Tens × tens gives hundreds, tens + tens gives tens, and the last digit is 1.',
    () {
      final x = r(2, 9), y = r(2, 9), a = 10 * x + 1, b = 10 * y + 1, ans = a * b;
      return Problem('$a × $b', ans, [
        'Tens × tens: $x × $y = ${x * y} → ${x * y * 100}',
        'Tens + tens: $x + $y = ${x + y} → ${(x + y) * 10}',
        'Units: 1 × 1 = 1',
        '${x * y * 100} + ${(x + y) * 10} + 1 = $ans',
      ]);
    },
  );
  add(
    mulCat,
    'sameT',
    'Same tens digit',
    'Add the units of one to the other number, multiply by the round tens, then add units × units.',
    () {
      final tt = r(1, 9), u = r(1, 9), v = r(1, 9), a = 10 * tt + u, b = 10 * tt + v, ans = a * b;
      return Problem('$a × $b', ans, [
        '$a + $v = ${a + v}',
        '× ${10 * tt} = ${(a + v) * 10 * tt}',
        'Units × units: $u × $v = ${u * v}',
        '${(a + v) * 10 * tt} + ${u * v} = $ans',
      ]);
    },
  );
  add(
    mulCat,
    'same10',
    'Same tens, units make 10',
    'For pairs like 43 × 47: tens × (tens + 1), then write units × units as two digits.',
    () {
      final tt = r(1, 9), u = r(1, 9), v = 10 - u, a = 10 * tt + u, b = 10 * tt + v, ans = a * b;
      return Problem('$a × $b', ans, [
        'Same tens ($tt), units add to 10 ($u + $v)',
        '$tt × ${tt + 1} = ${tt * (tt + 1)}',
        '$u × $v = ${p2(u * v)}',
        'Join: $ans',
      ]);
    },
  );
  add(
    mulCat,
    'diffsq',
    'Equal distance from a round number',
    'For pairs like 48 × 52: square the middle, subtract the square of the distance.',
    () {
      final m = 10 * r(2, 9), d = r(1, 6), a = m - d, b = m + d, ans = a * b;
      return Problem('$a × $b', ans, [
        'Both are $d away from $m',
        '$m² = ${m * m}',
        '$d² = ${d * d}',
        '${m * m} − ${d * d} = $ans',
      ]);
    },
  );
  add(
    mulCat,
    'near100',
    'Two numbers near 100',
    'Find how far each is below 100. Cross-subtract for the hundreds, multiply the gaps for the rest.',
    () {
      final a = r(88, 99), b = r(91, 99), da = 100 - a, db = 100 - b, left = a - db, right = da * db, ans = a * b;
      return Problem('$a × $b', ans, [
        'Gaps below 100: $a → $da, $b → $db',
        'Cross-subtract: $a − $db = $left',
        'Multiply the gaps: $da × $db = $right',
        right < 100 ? 'Join as $left | ${p2(right)} = $ans' : '$right spills over: ${left}00 + $right = $ans',
      ]);
    },
  );
  add(
    mulCat,
    'cross',
    'Any 2-digit × 2-digit',
    'Vertically and crosswise: units × units, then the two cross products, then tens × tens, carrying as you go.',
    () {
      final a = r(12, 49), b = r(12, 49);
      final a1 = a ~/ 10, a0 = a % 10, b1 = b ~/ 10, b0 = b % 10;
      final rr = a0 * b0, c1 = rr ~/ 10, m = a1 * b0 + a0 * b1 + c1, c2 = m ~/ 10, l = a1 * b1 + c2, ans = a * b;
      return Problem('$a × $b', ans, [
        'Units: $a0 × $b0 = $rr → write ${rr % 10}${c1 != 0 ? ', carry $c1' : ''}',
        'Cross: $a1×$b0 + $a0×$b1${c1 != 0 ? ' + $c1' : ''} = $m → write ${m % 10}${c2 != 0 ? ', carry $c2' : ''}',
        'Tens: $a1 × $b1${c2 != 0 ? ' + $c2' : ''} = $l',
        'Read it off: $ans',
      ]);
    },
  );

  // ---------- division ----------
  dv(2, 'Split into parts that halve easily, halve each, then add.', () => 2 * r(13, 499), (n, a) {
    final big = n >= 200 ? n ~/ 200 * 200 : n ~/ 20 * 20, rest = n - big;
    return rest != 0
        ? ['$n = $big + $rest', 'Halves: ${big ~/ 2} + ${rest ~/ 2}', '= ${f(a)}']
        : ['Half of $n = ${f(a)}'];
  });
  List<String> Function(int, num) splitDiv(int k) => (n, a) {
    final big = n ~/ (10 * k) * 10 * k, rest = n - big;
    return rest != 0
        ? [
            '$n = $big + $rest',
            '$big ÷ $k = ${big ~/ k}',
            '$rest ÷ $k = ${rest ~/ k}',
            '${big ~/ k} + ${rest ~/ k} = ${f(a)}',
          ]
        : ['$n = ${n ~/ 10} × 10', '${n ~/ 10} ÷ $k = ${n ~/ (10 * k)}', '× 10 = ${f(a)}'];
  };
  dv(3, 'Break it into parts that 3 goes into, divide each, then add.', () => 3 * r(12, 140), splitDiv(3));
  dv(4, 'Halve it, then halve again.', () => 4 * r(13, 249), (n, a) => ['Half: ${n ~/ 2}', 'Half again: ${f(a)}']);
  dv(
    5,
    'Dividing by 5 is doubling, then dividing by 10.',
    () => r(13, 499),
    (n, a) => ['Double $n: ${2 * n}', '÷ 10 = ${f(a)}'],
  );
  dv(6, 'Halve it, then divide by 3.', () => 6 * r(12, 99), (n, a) => ['Half: ${n ~/ 2}', '${n ~/ 2} ÷ 3 = ${f(a)}']);
  dv(7, 'Break it into parts that 7 goes into, divide each, then add.', () => 7 * r(12, 140), splitDiv(7));
  dv(8, 'Halve three times.', () => 8 * r(12, 124), (n, a) => ['Half: ${n ~/ 2}', 'Half: ${n ~/ 4}', 'Half: ${f(a)}']);
  dv(
    9,
    'Divide by 3, then by 3 again.',
    () => 9 * r(12, 111),
    (n, a) => ['$n ÷ 3 = ${n ~/ 3}', '${n ~/ 3} ÷ 3 = ${f(a)}'],
  );
  dv(
    15,
    'Double it, divide by 3, then divide by 10.',
    () => 15 * r(4, 66),
    (n, a) => ['Double $n: ${2 * n}', '${2 * n} ÷ 3 = ${2 * n ~/ 3}', '÷ 10 = ${f(a)}'],
  );
  dv(
    20,
    'Halve it, then divide by 10.',
    () => rng.nextDouble() < .6 ? 20 * r(2, 49) : r(30, 999),
    (n, a) => ['Half of $n = ${f(n / 2)}', '÷ 10 = ${f(a)}'],
  );
  dv(25, 'Multiply by 4, then divide by 100.', () => r(30, 999), (n, a) => ['$n × 4 = ${4 * n}', '÷ 100 = ${f(a)}']);
  dv(
    40,
    'Halve twice, then divide by 10.',
    () => rng.nextDouble() < .6 ? 40 * r(2, 24) : 10 * r(3, 99),
    (n, a) => ['Quarter of $n = ${f(n / 4)}', '÷ 10 = ${f(a)}'],
  );
  dv(50, 'Double it, then divide by 100.', () => r(30, 999), (n, a) => ['Double $n: ${2 * n}', '÷ 100 = ${f(a)}']);
  dv(
    0.2,
    'Dividing by 0.2 is multiplying by 5.',
    () => r(12, 199),
    (n, a) => ['÷ 0.2 is × 5', '$n × 10 = ${10 * n}, half is ${f(a)}'],
  );
  dv(
    0.25,
    'Dividing by 0.25 is multiplying by 4: double twice.',
    () => r(12, 199),
    (n, a) => ['÷ 0.25 is × 4', 'Double: ${2 * n}', 'Double: ${f(a)}'],
  );
  dv(0.5, 'Dividing by 0.5 is doubling.', () => r(13, 499), (n, a) => ['÷ 0.5 is × 2', '$n × 2 = ${f(a)}']);
  add(
    divCat,
    'short',
    'Short division',
    'Go digit by digit from the left, carrying each remainder into the next digit.',
    () {
      final d = r(3, 9), q = r(102, 999), n = d * q;
      var rem = 0;
      var qs = '';
      final st = <String>[];
      for (final ch in n.toString().split('')) {
        final c = rem * 10 + int.parse(ch), x = c ~/ d;
        rem = c % d;
        if (qs.isEmpty && x == 0) continue;
        qs += '$x';
        st.add('$c ÷ $d = $x${rem != 0 ? ', carry $rem' : ''}');
      }
      st.add('Read the digits: $q');
      return Problem('$n ÷ $d', q, st);
    },
  );

  // ---------- squares ----------
  for (var aa = 1; aa <= 9; aa++) {
    final lo = 10 * aa;
    final big = aa;
    final rule = big == 4
        ? 'Count down from 50: 25 minus that gap gives the hundreds, the gap squared gives the last two digits.'
        : big == 5
        ? '25 plus the units digit gives the hundreds; the units digit squared gives the last two digits.'
        : big == 9
        ? 'Find the gap below 100: the number minus the gap gives the hundreds, the gap squared gives the last two digits.'
        : 'Add the units digit to the number, multiply by $lo, then add the units digit squared.';
    add(sqCat, 'sq$lo', 'Square numbers $lo–${lo + 9}', rule, () {
      final u = r(1, 9), n = lo + u, ans = n * n;
      List<String> st;
      if (big == 4) {
        final d = 50 - n;
        st = ['$n is $d below 50', '25 − $d = ${25 - d} hundreds', '$d² = ${p2(d * d)}', '= $ans'];
      } else if (big == 5) {
        st = ['Units digit: $u', '25 + $u = ${25 + u} hundreds', '$u² = ${p2(u * u)}', '= $ans'];
      } else if (big == 9) {
        final d = 100 - n;
        st = ['$n is $d below 100', '$n − $d = ${n - d} hundreds', '$d² = ${p2(d * d)}', '= $ans'];
      } else {
        st = [
          '$n + $u = ${n + u}',
          '${n + u} × $lo = ${(n + u) * lo}',
          '$u² = ${u * u}',
          '${(n + u) * lo} + ${u * u} = $ans',
        ];
      }
      return Problem('$n²', ans, st);
    });
  }
  add(
    sqCat,
    'sq100',
    'Square numbers 100–109',
    'The number plus its units digit gives the hundreds; the units digit squared gives the last two digits.',
    () {
      final u = r(1, 9), n = 100 + u, ans = n * n;
      return Problem('$n²', ans, ['$n + $u = ${n + u} hundreds', '$u² = ${p2(u * u)}', 'Join: $ans']);
    },
  );
  add(
    sqCat,
    'sq5',
    'Square numbers ending in 5',
    'Multiply the tens by the next number up, then write 25 after it.',
    () {
      final tt = r(1, 19), n = 10 * tt + 5, ans = n * n;
      return Problem('$n²', ans, [
        'Tens part: $tt',
        '$tt × ${tt + 1} = ${tt * (tt + 1)}',
        'Write 25 after it',
        '= $ans',
      ]);
    },
  );
  void sqAB(String id, String name, String rule, List<int> Function() mk) => add(sqCat, id, name, rule, () {
    final v = mk();
    final a = v[0], b = v[1], s = v[2], n = a + s * b, ans = n * n, sg = s > 0 ? '+' : '−';
    return Problem('$n²', ans, [
      '$n = $a $sg $b',
      '$a² = ${a * a}',
      '2 × $a × $b = ${2 * a * b}',
      '$b² = ${b * b}',
      '${a * a} $sg ${2 * a * b} + ${b * b} = $ans',
    ]);
  });
  sqAB(
    'sq05',
    'Square numbers ending in 05',
    'Treat it as (hundreds + 5)²: square the hundreds, add 2 × hundreds × 5, then add 25.',
    () => [100 * r(1, 9), 5, 1],
  );
  sqAB(
    'sq15',
    'Square numbers ending in 15',
    'Treat it as (hundreds + 15)²: square the hundreds, add 2 × hundreds × 15, then add 225.',
    () => [100 * r(1, 9), 15, 1],
  );
  sqAB(
    'sq25',
    'Square numbers ending in 25',
    'Treat it as (hundreds + 25)²: square the hundreds, add 50 × hundreds, then add 625.',
    () => [100 * r(1, 9), 25, 1],
  );
  sqAB(
    'sq75',
    'Square numbers ending in 75',
    'Treat it as (next hundred − 25)²: square that hundred, subtract 50 × it, then add 625.',
    () => [100 * r(2, 10), 25, -1],
  );
  sqAB(
    'sq95',
    'Square numbers ending in 95',
    'Treat it as (next hundred − 5)²: square that hundred, subtract 10 × it, then add 25.',
    () => [100 * r(2, 10), 5, -1],
  );
  sqAB(
    'sq125',
    'Square numbers ending in 125',
    'Treat it as (thousands + 125)²: square the thousands, add 250 × thousands, then add 15625.',
    () => [1000 * r(1, 9), 125, 1],
  );
  add(
    sqCat,
    'sq0',
    'Square numbers ending in zeros',
    'Square the part before the zeros, then write twice as many zeros.',
    () {
      final k = nz(2, 25), z = pick([1, 1, 2]), n = k * ipow(10, z), ans = n * n;
      return Problem('$n²', ans, [
        '$n is $k with $z zero${z > 1 ? 's' : ''}',
        '$k² = ${k * k}',
        'Write ${2 * z} zeros: $ans',
      ]);
    },
  );
  add(
    sqCat,
    'sq2',
    'Square any 2-digit number',
    'Round to the nearest 10, move the other way by the same amount, multiply those, then add the distance squared.',
    () {
      final n = nz(11, 99),
          rr = n % 10 >= 5 ? n + 10 - n % 10 : n - n % 10,
          d = (rr - n).abs(),
          m = 2 * n - rr,
          ans = n * n;
      return Problem('$n²', ans, [
        'Round $n ${rr > n ? 'up' : 'down'} $d to $rr',
        'Move ${rr > n ? 'down' : 'up'} $d instead: $m',
        '$rr × $m = ${rr * m}',
        'Add $d² = ${d * d}: $ans',
      ]);
    },
  );

  // ---------- powers and roots ----------
  const squ = {
    0: [0],
    1: [1, 9],
    4: [2, 8],
    5: [5],
    6: [4, 6],
    9: [3, 7],
  };
  add(
    prCat,
    'sqrt',
    'Square root of a perfect square',
    'Split off the last two digits. The biggest square that fits the front gives the tens digit; the last digit narrows the units to one or two choices.',
    () {
      final root = nz(11, 99), n = root * root, front = n ~/ 100;
      var tt = 1;
      while ((tt + 1) * (tt + 1) <= front) {
        tt++;
      }
      final u = n % 10, c = squ[u]!;
      final st = [
        'Split: $front | ${p2(n % 100)}',
        'Largest square in $front: $tt² = ${tt * tt}, so the tens digit is $tt',
        'It ends in $u, so the units digit is ${c.join(' or ')}',
      ];
      if (c.length > 1) {
        final m = 10 * tt + 5, isBig = n > m * m;
        st.add('$m² = ${m * m}; $n is ${isBig ? 'bigger' : 'smaller'}, so take ${isBig ? c[1] : c[0]}');
      }
      st.add('√$n = $root');
      return Problem('√$n', root, st);
    },
  );
  const cu = {0: 0, 1: 1, 2: 8, 3: 7, 4: 4, 5: 5, 6: 6, 7: 3, 8: 2, 9: 9};
  add(
    prCat,
    'cbrt',
    'Cube root of a perfect cube',
    'Drop the last three digits: the biggest cube that fits the rest gives the tens. Each last digit belongs to exactly one units digit.',
    () {
      final root = nz(11, 99), n = ipow(root, 3), front = n ~/ 1000;
      var tt = 1;
      while (ipow(tt + 1, 3) <= front) {
        tt++;
      }
      final u = n % 10;
      return Problem('∛$n', root, [
        'Drop the last three digits: $front | ${(n % 1000).toString().padLeft(3, '0')}',
        'Largest cube in $front: $tt³ = ${ipow(tt, 3)}, so the tens digit is $tt',
        'It ends in $u, and only ${cu[u]}³ ends in $u: units digit ${cu[u]}',
        '∛$n = $root',
      ]);
    },
  );
  add(
    prCat,
    'root5',
    'Fifth root of a 5th power',
    'Drop the last five digits: the biggest 5th power that fits the rest gives the tens. A 5th power ends in the same digit as its root.',
    () {
      final root = nz(11, 39), n = ipow(root, 5), front = n ~/ 100000;
      var tt = 1;
      while (ipow(tt + 1, 5) <= front) {
        tt++;
      }
      final u = n % 10;
      return Problem('⁵√$n', root, [
        'Drop the last five digits: $front | ${(n % 100000).toString().padLeft(5, '0')}',
        'Largest 5th power in $front: $tt⁵ = ${ipow(tt, 5)}, so the tens digit is $tt',
        'It ends in $u, so the units digit is $u',
        '= $root',
      ]);
    },
  );
  add(
    prCat,
    'cube',
    'Cube a 2-digit number',
    'A cube is the square times the number. Square first, then multiply by the tens and the units separately.',
    () {
      final n = nz(11, 29), s = n * n, tn = n ~/ 10 * 10, u = n % 10, ans = ipow(n, 3);
      return Problem('$n³', ans, [
        '$n² = $s',
        '$s × $tn = ${s * tn}',
        '$s × $u = ${s * u}',
        '${s * tn} + ${s * u} = $ans',
      ]);
    },
  );
  add(
    prCat,
    'pow2',
    'Powers of 2',
    'Remember 2⁵ = 32, 2¹⁰ = 1024, 2¹⁵ = 32768 and 2²⁰ = 1048576, then double or halve from the nearest one.',
    () {
      final e = r(4, 20);
      final an = [5, 10, 15, 20].reduce((b, x) => (x - e).abs() < (b - e).abs() ? x : b);
      final st = ['Nearest anchor: 2${sup(an)} = ${ipow(2, an)}'];
      var v = ipow(2, an);
      for (var i = an; i < e; i++) {
        v *= 2;
        st.add('× 2 = $v');
      }
      for (var i = an; i > e; i--) {
        v ~/= 2;
        st.add('÷ 2 = $v');
      }
      st.add('2${sup(e)} = ${ipow(2, e)}');
      return Problem('2${sup(e)}', ipow(2, e), st);
    },
  );

  // ---------- percentages ----------
  void pc(num p, String rule, int Function() mk, List<String> Function(int n, num a) steps) {
    add(pcCat, 'p${_numId(p)}', 'Find ${_numName(p)}%', rule, () {
      final n = mk();
      final ans = round6(n * p / 100);
      return Problem('${_numName(p)}% of $n', ans, steps(n, ans));
    });
  }

  pc(
    0.5,
    'Find 1%, then halve it.',
    () => 100 * r(2, 99),
    (n, a) => ['1% of $n = ${f(n / 100)}', 'Half of that: ${f(a)}'],
  );
  pc(1, 'Move the decimal point two places left.', () => r(120, 9999), (n, a) => ['$n ÷ 100 = ${f(a)}']);
  pc(
    5,
    'Find 10%, then halve it.',
    () => 10 * r(4, 199),
    (n, a) => ['10% of $n = ${f(n / 10)}', 'Half of that: ${f(a)}'],
  );
  pc(10, 'Move the decimal point one place left.', () => r(120, 9999), (n, a) => ['$n ÷ 10 = ${f(a)}']);
  pc(
    15,
    'Find 10%, then add half of it again.',
    () => 20 * r(2, 99),
    (n, a) => ['10% of $n = ${f(n / 10)}', '5% is half of that: ${f(n / 20)}', '${f(n / 10)} + ${f(n / 20)} = ${f(a)}'],
  );
  pc(20, 'Find 10%, then double it.', () => 10 * r(3, 299), (n, a) => ['10% of $n = ${f(n / 10)}', 'Double: ${f(a)}']);
  pc(
    25,
    'A quarter: halve, then halve again.',
    () => 4 * r(5, 250),
    (n, a) => ['Half of $n = ${f(n / 2)}', 'Half again: ${f(a)}'],
  );
  pc(40, 'Find 10%, then multiply by 4.', () => 10 * r(3, 99), (n, a) => ['10% of $n = ${f(n / 10)}', '× 4 = ${f(a)}']);
  pc(50, 'Just halve it.', () => 2 * r(13, 999), (n, a) => ['Half of $n = ${f(a)}']);
  pc(
    75,
    'Half, plus half of that half.',
    () => 4 * r(5, 250),
    (n, a) => ['50%: ${f(n / 2)}', '25%: ${f(n / 4)}', '${f(n / 2)} + ${f(n / 4)} = ${f(a)}'],
  );
  pc(
    150,
    'The number plus half of it.',
    () => 2 * r(10, 500),
    (n, a) => ['100%: $n', '50%: ${f(n / 2)}', '$n + ${f(n / 2)} = ${f(a)}'],
  );
  pc(200, 'Double it.', () => r(13, 999), (n, a) => ['$n × 2 = ${f(a)}']);
  pc(
    250,
    'Double it, then add half of it.',
    () => 2 * r(10, 300),
    (n, a) => ['200%: ${2 * n}', '50%: ${f(n / 2)}', '${2 * n} + ${f(n / 2)} = ${f(a)}'],
  );
  pc(300, 'Triple it.', () => r(13, 500), (n, a) => ['$n × 2 = ${2 * n}', '${2 * n} + $n = ${f(a)}']);
  pc(500, 'Times 5: half of times 10.', () => r(13, 500), (n, a) => ['$n × 10 = ${10 * n}', 'Half: ${f(a)}']);
  pc(
    750,
    'Times 10, minus a quarter of that.',
    () => 4 * r(3, 100),
    (n, a) => ['1000%: ${10 * n}', 'A quarter of that: ${f(10 * n / 4)}', '${10 * n} − ${f(10 * n / 4)} = ${f(a)}'],
  );
  add(
    pcCat,
    'phund',
    'Percent of whole hundreds',
    'x% of each hundred is x, so multiply x by the number of hundreds.',
    () {
      final x = r(2, 99), h = r(2, 9), n = 100 * h;
      return Problem('$x% of $n', x * h, ['$x% of each hundred is $x', '$n has $h hundreds', '$x × $h = ${x * h}']);
    },
  );
  add(pcCat, 'pswap', 'Swap the percentage', 'x% of y equals y% of x. Pick whichever order is easier.', () {
    final y = pick([10, 20, 25, 50]);
    const fr = {
      10: ['one tenth', 10],
      20: ['one fifth', 5],
      25: ['a quarter', 4],
      50: ['half', 2],
    };
    final ff = fr[y]!;
    final x = y == 25
        ? 4 * r(3, 24)
        : y == 50
        ? 2 * r(6, 49)
        : y == 20
        ? 5 * r(3, 19)
        : r(12, 99);
    final ans = round6(x / (ff[1] as int));
    return Problem('$x% of $y', ans, [
      'Swap them: $x% of $y = $y% of $x',
      '$y% is ${ff[0]}: $x ÷ ${ff[1]} = ${f(ans)}',
    ]);
  });

  // ---------- add and subtract ----------
  add(
    asCat,
    'addr',
    'Add numbers near a hundred',
    'Round the awkward number up to a hundred, add, then take back what you borrowed.',
    () {
      final rr = 100 * r(2, 9), k = r(1, 4), a = rr - k, b = r(103, 899), ans = a + b;
      return Problem('$a + $b', ans, ['$a is $rr − $k', '$rr + $b = ${rr + b}', 'Take back $k: $ans']);
    },
  );
  add(
    asCat,
    'subr',
    'Subtract numbers near a hundred',
    'Subtract the round number instead, then add back what you took away too much.',
    () {
      final a = r(300, 999), rr = 100 * r(2, a ~/ 100), k = r(1, 4), b = rr - k, ans = a - b;
      return Problem('$a − $b', ans, [
        '$b is $rr − $k',
        '$a − $rr = ${a - rr}',
        'You took $k too many, add it back: $ans',
      ]);
    },
  );
  add(
    asCat,
    'addlr',
    'Add left to right',
    'Add the hundreds first, then the tens, then the units, keeping a running total.',
    () {
      final a = r(120, 899), b = nz(111, 899), h = b ~/ 100 * 100, tt = b % 100 ~/ 10 * 10, u = b % 10, ans = a + b;
      final st = ['$a + $h = ${a + h}'];
      if (tt != 0) st.add('+ $tt = ${a + h + tt}');
      st.add('+ $u = $ans');
      return Problem('$a + $b', ans, st);
    },
  );
  add(
    asCat,
    'subup',
    'Subtract by counting up',
    'Count up from the smaller number to the next round hundred, then to the bigger number, and add the jumps.',
    () {
      final b = nz(121, 689), rr = (b / 100).ceil() * 100, a = r(rr + 12, 999), ans = a - b;
      return Problem('$a − $b', ans, [
        '$b up to $rr: +${rr - b}',
        '$rr up to $a: +${a - rr}',
        '${rr - b} + ${a - rr} = $ans',
      ]);
    },
  );
  void fromP(int p) =>
      add(asCat, 's$p', 'Subtract from $p', 'Take every digit from 9, except the last, which you take from 10.', () {
        final l = p.toString().length - 1;
        var n = r(ipow(10, l - 1) + 1, p - 1);
        if (n % 10 == 0) n += 1;
        final d = n.toString().padLeft(l, '0').split('').map(int.parse).toList();
        final ans = p - n;
        const names = ['Units', 'Tens', 'Hundreds', 'Thousands'];
        return Problem('$p − $n', ans, [
          for (var i = 0; i < d.length; i++)
            i < l - 1 ? '${names[l - 1 - i]}: 9 − ${d[i]} = ${9 - d[i]}' : 'Units: 10 − ${d[i]} = ${10 - d[i]}',
          '= $ans',
        ]);
      });
  fromP(1000);
  fromP(10000);

  return t;
}

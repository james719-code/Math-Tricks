import 'dart:math' as math;

final math.Random rng = math.Random();

/// Random integer in [a, b], inclusive.
int r(int a, int b) => a + rng.nextInt(b - a + 1);

T pick<T>(List<T> a) => a[rng.nextInt(a.length)];

/// Random integer in [a, b] that does not end in 0.
int nz(int a, int b) {
  int v;
  do {
    v = r(a, b);
  } while (v % 10 == 0);
  return v;
}

/// Formats a number the way the trick steps show it: integers plainly,
/// other values rounded to at most 4 decimals with trailing zeros removed.
String fmt(num n) {
  if (n is int) return n.toString();
  if (n == n.roundToDouble() && n.abs() < 9e15) return n.round().toString();
  final s = double.parse(n.toStringAsFixed(4));
  if (s == s.roundToDouble()) return s.round().toString();
  return s.toString();
}

/// Rounds to 6 decimals, returning an int when the value is whole.
num round6(num n) {
  final d = double.parse(n.toStringAsFixed(6));
  return d == d.roundToDouble() ? d.round() : d;
}

String p2(int n) => n.toString().padLeft(2, '0');

const _sup = '⁰¹²³⁴⁵⁶⁷⁸⁹';
String sup(int n) => n.toString().split('').map((c) => _sup[int.parse(c)]).join();

int ipow(int b, int e) {
  var v = 1;
  for (var i = 0; i < e; i++) {
    v *= b;
  }
  return v;
}

bool sameAnswer(num a, num b) => (a - b).abs() < 1e-6;

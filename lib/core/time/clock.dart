/// Source of "now". Injected so tests can control time.
class Clock {
  const Clock();

  DateTime nowUtc() => DateTime.now().toUtc();
}

class FixedClock extends Clock {
  FixedClock(this.now);

  DateTime now;

  @override
  DateTime nowUtc() => now.toUtc();

  void advance(Duration d) => now = now.add(d);
}

import 'dart:async';

/// Lets several streams read one Firestore listener.
///
/// The first subscriber of a key opens its query, later ones join it and get
/// the latest value at once, and the last one to leave closes it. A query that
/// failed is never joined, because Firestore has ended it: whoever subscribes
/// next, such as a provider being retried, opens a new one.
class SharedQueries<T> {
  final _open = <String, _SharedQuery<T>>{};

  /// The query of [key], opened with [open] when nobody is listening to it.
  Stream<T> watch(String key, Stream<T> Function() open) =>
      Stream.multi((subscriber) {
        final query = _open[key] ??= _SharedQuery(
          open,
          onEnded: (query) {
            if (identical(_open[key], query)) _open.remove(key);
          },
        );
        query.add(subscriber);
      });
}

class _SharedQuery<T> {
  _SharedQuery(this._source, {required this.onEnded});

  final Stream<T> Function() _source;
  final void Function(_SharedQuery<T> query) onEnded;

  final _subscribers = <MultiStreamController<T>>[];
  StreamSubscription<T>? _subscription;

  /// In a list, because the value itself may be null.
  List<T> _latest = const [];

  void add(MultiStreamController<T> subscriber) {
    _subscribers.add(subscriber);
    subscriber.onCancel = () => _remove(subscriber);
    _latest.forEach(subscriber.add);
    _subscription ??= _source().listen(
      (value) {
        _latest = [value];
        for (final subscriber in [..._subscribers]) {
          subscriber.add(value);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        onEnded(this);
        for (final subscriber in [..._subscribers]) {
          subscriber.addError(error, stackTrace);
        }
      },
      onDone: () {
        onEnded(this);
        for (final subscriber in [..._subscribers]) {
          unawaited(subscriber.close());
        }
      },
    );
  }

  Future<void>? _remove(MultiStreamController<T> subscriber) {
    _subscribers.remove(subscriber);
    if (_subscribers.isNotEmpty) return null;
    onEnded(this);
    return _subscription?.cancel();
  }
}

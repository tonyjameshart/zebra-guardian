import 'dart:async';

/// The shared skeleton behind the repository's multi-stream
/// watch combiners, extracted from the hand-rolled copies in
/// `LogRepository.watchTodayData` and `watchInsightsData`
/// (2026-11-10 code review, batch B6 / finding F2).
///
/// Semantics, identical to the hand-rolled originals: subscribe
/// to every source; keep each source's latest value in a slot;
/// emit through the combine callback only once every source has
/// produced a value, then again on each new value. Source errors
/// forward to the combined stream. When the last listener
/// cancels, every source subscription is cancelled and the
/// controller is closed. The typed wrappers keep the casts in
/// this one file; call sites see only their own value types.
Stream<R> combineWatch3<A, B, C, R>(
  Stream<A> sourceA,
  Stream<B> sourceB,
  Stream<C> sourceC,
  R Function(A a, B b, C c) combine,
) {
  return _combineLatest([
    sourceA,
    sourceB,
    sourceC,
  ], (values) => combine(values[0] as A, values[1] as B, values[2] as C));
}

/// The six-source form; see [combineWatch3].
Stream<R> combineWatch6<A, B, C, D, E, F, R>(
  Stream<A> sourceA,
  Stream<B> sourceB,
  Stream<C> sourceC,
  Stream<D> sourceD,
  Stream<E> sourceE,
  Stream<F> sourceF,
  R Function(A a, B b, C c, D d, E e, F f) combine,
) {
  return _combineLatest(
    [sourceA, sourceB, sourceC, sourceD, sourceE, sourceF],
    (values) => combine(
      values[0] as A,
      values[1] as B,
      values[2] as C,
      values[3] as D,
      values[4] as E,
      values[5] as F,
    ),
  );
}

/// The eight-source form; see [combineWatch3].
Stream<R> combineWatch8<A, B, C, D, E, F, G, H, R>(
  Stream<A> sourceA,
  Stream<B> sourceB,
  Stream<C> sourceC,
  Stream<D> sourceD,
  Stream<E> sourceE,
  Stream<F> sourceF,
  Stream<G> sourceG,
  Stream<H> sourceH,
  R Function(A a, B b, C c, D d, E e, F f, G g, H h) combine,
) {
  return _combineLatest(
    [sourceA, sourceB, sourceC, sourceD, sourceE, sourceF, sourceG, sourceH],
    (values) => combine(
      values[0] as A,
      values[1] as B,
      values[2] as C,
      values[3] as D,
      values[4] as E,
      values[5] as F,
      values[6] as G,
      values[7] as H,
    ),
  );
}

Stream<R> _combineLatest<R>(
  List<Stream<Object?>> sources,
  R Function(List<Object?> values) combine,
) {
  late StreamController<R> controller;
  final slots = List<Object?>.filled(sources.length, null);
  final arrived = List<bool>.filled(sources.length, false);
  var arrivedCount = 0;
  final subscriptions = <StreamSubscription<Object?>>[];

  Timer? pending;
  void emitIfReady() {
    if (arrivedCount != sources.length || controller.isClosed) {
      return;
    }
    // Coalesce multi-table writes: one re-analysis per burst (H3).
    pending?.cancel();
    pending = Timer(const Duration(milliseconds: 50), () {
      if (!controller.isClosed) {
        controller.add(combine(List<Object?>.of(slots)));
      }
    });
  }

  controller = StreamController<R>(
    onListen: () {
      for (var i = 0; i < sources.length; i++) {
        final index = i;
        subscriptions.add(
          sources[index].listen((value) {
            if (!arrived[index]) {
              arrived[index] = true;
              arrivedCount++;
            }
            slots[index] = value;
            emitIfReady();
          }, onError: controller.addError),
        );
      }
    },
    onCancel: () {
      pending?.cancel();
      for (final subscription in subscriptions) {
        subscription.cancel();
      }
      subscriptions.clear();
      controller.close();
    },
  );
  return controller.stream;
}

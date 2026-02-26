import 'package:event/event.dart';
import 'package:vsmt_app/data/constants.dart';
import 'package:vsmt_app/data/metrics.dart';
import 'package:vsmt_app/data/circular_buffer.dart';
import 'package:vsmt_app/model/model_base.dart';

class SeriesUpdatedArgs<T> extends EventArgs {
  T value;

  SeriesUpdatedArgs(this.value);
}

typedef SeriesUpdatedHandler<T> = Function(SeriesUpdatedArgs<T>);

class SeriesDataProvider<T> extends ModelBase {
  final Map<ClientID, CircularBuffer<T>> _data = {};
  final Map<ClientID, Event<SeriesUpdatedArgs<T>>> _subscriptions = {};
  final T defaultValue;

  SeriesDataProvider(this.defaultValue) {
    _data[Constants.hostID] = CircularBuffer(defaultValue: defaultValue);
  }

  void subscribeForSeriesUpdate(ClientID id, SeriesUpdatedHandler<T> handler) {
    synchronized(() {
      _subscriptions.putIfAbsent(id, () => Event()).subscribe(handler);
    });
  }

  void unsubscribeForSeriesUpdate(
    ClientID id,
    SeriesUpdatedHandler<T> handler,
  ) {
    synchronized(() {
      _subscriptions[id]?.unsubscribe(handler);
    });
  }

  T getMostRecent(ClientID id) => _data[id]!.last();

  Future<List<T>> getSeries(ClientID id) =>
      synchronized(() => _data[id]!.flatten());

  Future<List<R>> getSeriesWith<R>(
    ClientID id,
    R Function(T) extractor,
  ) async => synchronized(() => _data[id]!.flattenWith(extractor));

  void update(ClientID id, T data) {
    synchronized(() {
      if (!_data.containsKey(id)) {
        _data[id] = CircularBuffer(defaultValue: defaultValue);
      }
      _data[id]!.pushFront(data);
    });
    _subscriptions[id]?.broadcast(SeriesUpdatedArgs<T>(data));
  }

  void remove(ClientID id) {
    synchronized(() => _data.remove(id));
    notify();
  }
}

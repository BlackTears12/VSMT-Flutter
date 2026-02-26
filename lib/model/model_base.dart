import 'package:event/event.dart';
import 'package:vsmt_app/model/syncronizable.dart';

typedef ModelUpdatedHandler = void Function(EventArgs);

class ModelBase extends Syncronizable {
  final Event _updated = Event();

  void notify() => _updated.broadcast();

  void subscribe(ModelUpdatedHandler onUpdated) =>
      _updated.subscribe(onUpdated);

  void unSubscribe(ModelUpdatedHandler onUpdated) =>
      _updated.unsubscribe(onUpdated);
}

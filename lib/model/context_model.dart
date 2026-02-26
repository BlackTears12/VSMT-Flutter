import 'package:vsmt_app/data/constants.dart';
import 'package:vsmt_app/data/metrics.dart';
import 'package:vsmt_app/model/model_base.dart';

class ContextModel extends ModelBase {
  ClientID _context = Constants.hostID;

  ClientID get context => _context;

  factory ContextModel() => _instance;

  void setContext(ClientID id) {
    synchronized(() {
      if (_context == id) {
        return;
      }
      _context = id;
      notify();
    });
  }

  static final ContextModel _instance = ContextModel._create();
  ContextModel._create();
}

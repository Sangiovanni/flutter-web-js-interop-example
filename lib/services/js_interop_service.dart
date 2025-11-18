import 'dart:convert';
import 'dart:js_interop';

@JS()
external void _showAlert(String message);

@JS()
external String _getData();

@JS()
external String _getJsonData();

@JS()
external JSPromise<JSAny> _getAsyncData();

@JS()
external JSPromise<JSAny> _getAsyncJsonData();

class JsInteropService {
  String _data = '';
  final dynamic _jsonData = {};
  final dynamic _jsonAsyncData = {};

  String get data => _data;
  dynamic get jsonData => _jsonData;
  dynamic get jsonAsyncData => _jsonAsyncData;

  void showAlert(String message) {
    _showAlert(message);
  }

  void getData() {
    String data = _getData();
    _data = data;
  }

  void getJsonData() {
    String data = _getJsonData();
    final jsonData = jsonDecode(data);

    jsonData.forEach((key, value) {
      _jsonData[key] = value;
    });
  }

  Future<String> getAsyncData() async {
    // Await the resolution of the JavaScript promise
    final promiseResult = await _getAsyncData().toDart;

    // The result from the promise is a JSAny. You need to cast it and convert it to a Dart type.
    final dartData = (promiseResult as JSString).toDart;

    return dartData;
  }

  Future<Map<String, dynamic>> getAsyncJsonData() async {
    try {
      // The awaited promise will throw a Dart exception if the JS Promise rejects
      final promiseResult = await _getAsyncJsonData().toDart;

      // Use the dartify() extension method directly on the JSAny result.
      final dartData = promiseResult.dartify() as Map;

      // Explicitly cast the map to the desired type using .cast()
      final typedData = dartData.cast<String, dynamic>();

      typedData.forEach((key, value) {
        _jsonAsyncData[key] = value;
      });

      return typedData;
    } catch (e) {
      // This catch block handles the error thrown by the awaited future
      rethrow;
    }
  }
}

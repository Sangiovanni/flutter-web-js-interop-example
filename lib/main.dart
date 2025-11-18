import 'dart:async';
import 'dart:js_interop';

import 'package:embedded_project/services/js_interop_service.dart';
import 'package:flutter/material.dart';

// Create a typed extension on the Window object to listen for events
extension type JSWindow._(JSObject _) implements JSObject {
  external set onmessage(JSFunction? callback);
}

// from the JavaScript MessageEvent object.
extension type JSMessageEvent._(JSObject _) implements JSObject {
  external JSAny get data;
}

// Get the global window object
@JS('window')
external JSWindow get window;

void main() {
  runZonedGuarded(
    () {
      runApp(const MyApp());
    },
    (error, stackTrace) {
      debugPrint("Global error : $error");
    },
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<StatefulWidget> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  late final JsInteropService jsInteropService;
  String _receivedData = 'No data received yet.';
  final dynamic _dataFromJs = {};

  Future<String> _asyncData = Future.value('');
  Future<Map<String, dynamic>> _asyncJsonData = Future.value({});

  @override
  void initState() {
    super.initState();
    jsInteropService = JsInteropService();
    _listenForMessages();
  }

  void _listenForMessages() {
    window.onmessage = (JSAny event) {
      // Cast the JSAny event to the JSMessageEvent type to access the data property.
      final messageEvent = event as JSMessageEvent;

      // Now access the `data` property, which contains the payload from JS.
      final rawData = messageEvent.data.dartify();

      // Use .cast() to safely convert the generic map to the desired type.
      final data = (rawData as Map).cast<String, dynamic>();

      if (data['type'] == 'FROM_JS') {
        setState(() {
          _receivedData = data['payload'] as String;
        });
        data.forEach((key, value) {
          _dataFromJs[key] = value;
        });
      }
    }.toJS;
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Js interop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: Scaffold(
        appBar: AppBar(title: Text("Flutter Js interop")),
        body: Center(
          child: Column(
            spacing: 20,

            children: [
              Text(_receivedData),
              ElevatedButton(
                onPressed: () {
                  jsInteropService.showAlert('Hello from Flutter!');
                },
                child: Text('show alert'),
              ),
              ElevatedButton(
                onPressed: () {
                  jsInteropService.getData();
                  setState(() {});
                },
                child: Text('get data'),
              ),
              Text("Data from JS: ${jsInteropService.data}"),
              ElevatedButton(
                onPressed: () {
                  jsInteropService.getJsonData();
                  setState(() {});
                },
                child: Text('get json data'),
              ),
              Text("Json data from JS: ${jsInteropService.jsonData}"),
              ElevatedButton(
                onPressed: () {
                  _asyncData = jsInteropService.getAsyncData();
                  setState(() {});
                },
                child: Text('get async data'),
              ),
              FutureBuilder<String>(
                future: _asyncData,
                builder: (context, snapshot) {
                  return Text("Json async data from JS: ${snapshot.data}");
                },
              ),
              ElevatedButton(
                onPressed: () {
                  _asyncJsonData = jsInteropService.getAsyncJsonData();
                  setState(() {});
                },
                child: Text('getJsonAsyncData'),
              ),

              FutureBuilder<Map<String, dynamic>>(
                future: _asyncJsonData,
                builder: (context, snapshot) {
                  return Text("Json async data from JS: ${snapshot.data}");
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

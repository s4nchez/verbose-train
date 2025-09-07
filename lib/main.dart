import 'package:flutter/material.dart';
import 'package:tile_loading/home_page_model.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  final model = HomePageModel();
  runApp(MyApp(model));
}

class MyApp extends StatelessWidget {
  final HomePageModel model;

  const MyApp(this.model, {super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: MyHomePage(key: Key("home-page"), model: model),
    );
  }
}

class MyHomePage extends StatelessWidget {
  final HomePageModel model;

  const MyHomePage({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      onVisibilityChanged: (vi) => model.loadData(),
      key: key!,
      child: ValueListenableBuilder(
        valueListenable: model,
        builder: (_, value, __) {
          return Column(
            children: [
              Text('${model.value.title} v${model.value.version}'),
              ...decideWhatToShow(value),
            ],
          );
        },
      ),
    );
  }

  List<Widget> decideWhatToShow(LazyHomePage value) => switch (value) {
      LoadedHomePageData(:final rows) =>
        rows.map((row) => Text(row.name)).toList(),
      InitialHomePageData() => [],
    };
}

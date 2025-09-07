import 'package:flutter/material.dart';
import 'package:tile_loading/home_page_model.dart';
import 'package:tile_loading/card.dart';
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
      home: HomePage(key: Key("home-page"), model: model),
    );
  }
}

class HomePage extends StatelessWidget {
  final HomePageModel model;

  const HomePage({super.key, required this.model});

  @override
  Widget build(BuildContext context) => VisibilityDetector(
    onVisibilityChanged: (vi) => model.loadData(),
    key: key!,
    child: ValueListenableBuilder(
      valueListenable: model,
      builder: (_, value, __) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${model.value.title} v${model.value.version} (${model.value.runtimeType})',
            ),
          ),
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: ListView(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  children: [...decideWhatToShow(value, model)],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  List<Widget> decideWhatToShow(LazyHomePage value, HomePageModel model) =>
      switch (value) {
        LoadedHomePageData(sections: final rows) =>
          rows
              .map(
                (row) => Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SectionWidget(row, model, key: Key(row.name)),
                ),
              )
              .toList(),
        InitialHomePageData() => [],
      };
}

class SectionWidget extends StatelessWidget {
  final HomePageModel model;
  final SectionData sectionData;

  const SectionWidget(this.sectionData, this.model, {super.key});

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      onVisibilityChanged: (vi) => model.loadSection(sectionData.sectionId),
      key: key!,
      child: Column(
        children: [
          Text(
            "${sectionData.name} (${sectionData.runtimeType})",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          SizedBox(
            height: 250,
            child: ListView(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              children: _decideWhatToShow(sectionData),
            ),
          ),
        ],
      ),
    );
  }

  _decideWhatToShow(SectionData sectionData) {
    return switch (sectionData) {
      LoadedRowData(:final items) =>
        items.map((item) {
          print('showing item ${item.id.value} (${item.runtimeType})');
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: ItemWidget(item, model, key: Key(item.id.value)),
          );
        }).toList(),
      InitialRowData() => [
        const SizedBox(
          height: 150,
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
    };
  }
}

class ItemWidget extends StatelessWidget {
  final HomePageModel model;
  final ItemData itemData;

  const ItemWidget(this.itemData, this.model, {super.key});

  @override
  Widget build(BuildContext context) => switch (itemData) {
    InitialItemData() => VisibilityDetector(
      onVisibilityChanged:
          (vi) => model.loadItem(itemData.id, itemData.sectionId),
      key: key!,
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [CircularProgressIndicator()],
        ),
      ),
    ),
    LoadedItemData() => RoundedInfoCard(
      title: itemData.id.value,
      description: "loaded",
    ),
  };
}

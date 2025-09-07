import 'package:flutter/cupertino.dart';

class HomePageModel extends ValueNotifier<LazyHomePage> {
  HomePageModel() : super(InitialHomePageData(0, 'Home Page'));

  void loadData() {

    final state = value;
    if(state is InitialHomePageData){
      print('Loading data...');
      value = state.load();
    }

  }
}

sealed class LazyHomePage {
  final int version;
  final String title;

  LazyHomePage(this.version, this.title);
}

class InitialHomePageData extends LazyHomePage {
  InitialHomePageData(super.title, super.version);

  LazyHomePage load() {
    return LoadedHomePageData(
      version + 1,
      title,
      rows: [
        InitialRowData('row 1'),
        InitialRowData('row 2'),
        InitialRowData('row 3'),
      ],
    );
  }
}

class LoadedHomePageData extends LazyHomePage {
  final List<RowData> rows;

  LoadedHomePageData(super.version, super.title, {this.rows = const []});
}

sealed class RowData {
  final String name;

  RowData(this.name);
}

enum LazyLoadingState { initial, loading, loaded, error }

sealed class Lazy<T> {}

abstract class LazyInitial<T> extends Lazy<T> {
  LazyInitial();

  Lazy<T> load();
}

abstract class LazyLoading<T> extends Lazy<T> {
  LazyLoading();

  Lazy<T> loaded();
}

abstract class LazyLoaded<T> extends Lazy<T> {
  LazyLoaded();
}

class InitialRowData extends RowData {
  InitialRowData(super.name);
}

class LoadingRowData extends RowData {
  LoadingRowData(super.name);
}

class LoadedRowData extends RowData {
  final String description;

  LoadedRowData(super.name, this.description);
}

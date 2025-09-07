import 'package:flutter/cupertino.dart';

class HomePageModel extends ValueNotifier<LazyHomePage> {
  HomePageModel() : super(InitialHomePageData(0, 'Home Page'));

  void loadData() {
    final state = value;
    if (state is InitialHomePageData) {
      value = state.load();
    }
  }

  void loadSection(SectionId id) {
    final state = value;
    if (state is LoadedHomePageData) {
      value = state.loadSection(id);
    }
  }

  void loadItem(ItemId id, SectionId sectionId) {
    final state = value;
    if (state is LoadedHomePageData) {
      value = state.loadItem(id, sectionId);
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

  LazyHomePage load() => LoadedHomePageData(
    version + 1,
    title,
    sections: List.generate(
      50,
      (index) => InitialRowData('row $index', SectionId(index)),
    ),
  );
}

class LoadedHomePageData extends LazyHomePage {
  final List<SectionData> sections;

  LoadedHomePageData(super.version, super.title, {this.sections = const []});

  LazyHomePage loadSection(SectionId id) => LoadedHomePageData(
    version + 1,
    title,
    sections:
        sections
            .map(
              (row) =>
                  (row is InitialRowData && row.sectionId == id)
                      ? row.loadItems()
                      : row,
            )
            .toList(),
  );

  LazyHomePage loadItem(ItemId id, SectionId sectionId) => LoadedHomePageData(
    version + 1,
    title,
    sections:
        sections
            .map(
              (section) =>
                  (section is LoadedRowData && section.sectionId == sectionId)
                      ? section.loadItem(id)
                      : section,
            )
            .toList(),
  );
}

extension type SectionId(int value) {}
extension type ItemId(String value) {}

sealed class SectionData {
  final SectionId sectionId;
  final String name;

  SectionData(this.name, this.sectionId);
}

class InitialRowData extends SectionData {
  InitialRowData(super.name, super.sectionId);

  SectionData loadItems() => LoadedRowData(
    name,
    sectionId,
    'Description for $sectionId',
    List.generate(
      10,
      (index) => InitialItemData(
        ItemId('$sectionId.$index'),
        sectionId,
      ),
    ),
  );
}

class LoadedRowData extends SectionData {
  final String description;
  final List<ItemData> items;

  LoadedRowData(super.name, super.sectionId, this.description, this.items);

  SectionData loadItem(ItemId id) => LoadedRowData(
    name,
    sectionId,
    description,
    items
        .map(
          (item) =>
              (item is InitialItemData && item.id == id) ? item.load() : item,
        )
        .toList(),
  );
}

sealed class ItemData {
  final SectionId sectionId;
  final ItemId id;

  ItemData(this.id, this.sectionId);
}

class InitialItemData extends ItemData {
  InitialItemData(super.id, super.sectionId);

  ItemData load() => LoadedItemData(
    id,
    sectionId,
    'Loaded $id',
    'Description for $id',
  );
}

class LoadedItemData extends ItemData {
  final String name;
  final String description;

  LoadedItemData(super.id, super.sectionId, this.name, this.description);
}

import 'package:flutter/material.dart';
import 'services/recycle_bin_service.dart';

class RecycleBinController extends ChangeNotifier {
  String categoryFilter = 'ALL';
  int autoPurgedCount = 0;

  Future<void> init() async {
    autoPurgedCount = await RecycleBinService.autoPurgeExpired();
    notifyListeners();
  }

  void setFilter(String filter) {
    categoryFilter = filter;
    notifyListeners();
  }

  BinList get items =>
      RecycleBinService.getAllDeletedItems(categoryFilter: categoryFilter);

  int countFor(String boxName) =>
      RecycleBinService.getAllDeletedItems(categoryFilter: boxName).length;

  Future<void> restore(String boxName, String key) async {
    await RecycleBinService.restoreItem(boxName, key);
    notifyListeners();
  }

  Future<void> deleteForever(String boxName, String key) async {
    await RecycleBinService.deleteForever(boxName, key);
    notifyListeners();
  }

  Future<int> emptyAll() async {
    final count = await RecycleBinService.emptyRecycleBin();
    notifyListeners();
    return count;
  }
}

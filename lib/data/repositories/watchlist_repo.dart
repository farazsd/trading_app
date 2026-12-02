import '../models/watchlist.dart';
import '../storage/local_storage.dart';

class WatchlistRepo {
  final LocalStorage storage;
  WatchlistRepo(this.storage);

  List<Watchlist> load() =>
      storage.loadWatchlists().map(Watchlist.fromJson).toList();

  Future<void> save(List<Watchlist> lists) async {
    await storage.saveWatchlists(lists.map((w) => w.toJson()).toList());
  }
}

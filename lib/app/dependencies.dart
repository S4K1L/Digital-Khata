import '../data/repositories/customer_repository.dart';
import '../data/repositories/entry_repository.dart';
import '../data/repositories/goods_repository.dart';
import '../data/repositories/journal.dart';
import '../data/repositories/pin_repository.dart';
import '../data/repositories/shop_repository.dart';
import '../data/repositories/sync_repository.dart';
import '../data/repositories/want_repository.dart';
import '../data/services/cloud_service.dart';
import '../data/services/local_store.dart';
import '../data/services/notice_service.dart';
import '../data/services/vault_service.dart';

/// Builds every repository once, in the order they depend on each other.
class Dependencies {
  Dependencies(this.store, {Remote? remote, Vault? vault, DateTime Function() now = DateTime.now})
    : sync = SyncRepository(store, remote),
      pin = PinRepository(vault ?? MemoryVault(), now: now) {
    journal = Journal(store, sync, notices);
    shop = ShopRepository(journal);
    goods = GoodsRepository(journal, shop);
    entries = EntryRepository(journal, shop, goods, now);
    customers = CustomerRepository(journal, shop, entries);
    wants = WantRepository(journal, shop, goods, now);
    if (store.waiting > 0) sync.nudge();
  }

  final Store store;
  final NoticeService notices = NoticeService();
  final SyncRepository sync;
  final PinRepository pin;
  late final Journal journal;
  late final ShopRepository shop;
  late final GoodsRepository goods;
  late final EntryRepository entries;
  late final CustomerRepository customers;
  late final WantRepository wants;

  /// Brings the khata of the shopkeeper's Google account to this phone. False if the account has none.
  Future<bool> bringBack() async {
    final found = await sync.bringBack();
    journal.forgetUndo();
    journal.refresh();
    if (!shop.shop.ready && found) shop.save(shop.shop.copyWith(ready: true));
    return found;
  }

  void dispose() {
    sync.dispose();
    journal.dispose();
    notices.dispose();
  }
}

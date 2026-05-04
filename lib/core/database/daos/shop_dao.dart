import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/shop_table.dart';

part 'shop_dao.g.dart';

@DriftAccessor(tables: [Shops])
class ShopDao extends DatabaseAccessor<AppDatabase> with _$ShopDaoMixin {
  ShopDao(super.db);

  Future<List<Shop>> getAllShops() => select(shops).get();

  Stream<List<Shop>> watchAllShops() => select(shops).watch();

  Future<Shop?> getShopById(int id) =>
      (select(shops)..where((s) => s.id.equals(id))).getSingleOrNull();

  Future<Shop?> getShopByPhone(String phone) =>
      (select(shops)..where((s) => s.phone.equals(phone))).getSingleOrNull();

  Future<int> insertShop(ShopsCompanion shop) => into(shops).insert(shop);

  Future<bool> updateShop(ShopsCompanion shop) => update(shops).replace(shop);

  Future<int> deleteShop(int id) =>
      (delete(shops)..where((s) => s.id.equals(id))).go();
}

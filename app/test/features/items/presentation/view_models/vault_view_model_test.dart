import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/features/items/presentation/view_models/vault_view_model.dart';

import '../../../../helpers/database.dart';
import '../../../../helpers/items.dart';

void main() {
  test('groups documents by category, in category order, skipping empty ones', () {
    final state = VaultViewModel.stateOf([
      doc('Car insurance', inDays: 10, category: ItemCategory.insurance),
      doc('Passport', inDays: 20),
      doc('Health card', inDays: 30, category: ItemCategory.insurance),
    ]);
    expect(state.groups.map((g) => g.category), [ItemCategory.identity, ItemCategory.insurance]);
    expect(state.groups[1].items.map((i) => i.title), ['Car insurance', 'Health card']);
    expect(state.isEmpty, isFalse);
  });

  test('is empty without documents', () {
    expect(VaultViewModel.stateOf(const []).isEmpty, isTrue);
  });

  test('follows the database', () async {
    final db = testDatabase();
    addTearDown(db.close);
    final container = ProviderContainer.test(overrides: [appDatabaseProvider.overrideWithValue(db)])
      ..listen(vaultViewModelProvider, (_, _) {});
    await DriftItemRepository(db).save(doc('Passport', inDays: 20));
    await pumpEventQueue();
    final state = await container.read(vaultViewModelProvider.future);
    expect(state.groups.single.items.single.title, 'Passport');
  });
}

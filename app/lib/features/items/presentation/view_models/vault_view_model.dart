import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'vault_view_model.freezed.dart';
part 'vault_view_model.g.dart';

/// Documents of one category, soonest expiry first.
typedef VaultGroup = ({ItemCategory category, List<Item> items});

/// What the Vault tab (`s-vault`) shows.
@freezed
abstract class VaultState with _$VaultState {
  const factory({
    /// Categories that hold at least one document, in the order the categories are listed.
    required List<VaultGroup> groups,
  }) = _VaultState;

  const new _();

  bool get isEmpty => groups.isEmpty;
}

/// ViewModel for the Vault tab (`s-vault`). No Flutter UI imports allowed here (AGENTS.md §4).
@riverpod
class VaultViewModel extends _$VaultViewModel {
  @override
  Stream<VaultState> build() => ref.watch(itemRepositoryProvider).watchActive().map(stateOf);

  /// Groups [items] (already in expiry order) by category.
  static VaultState stateOf(List<Item> items) => VaultState(
    groups: [
      for (final category in ItemCategory.values)
        if (items.where((i) => i.category == category).toList() case final inCategory
            when inCategory.isNotEmpty)
          (category: category, items: inCategory),
    ],
  );
}

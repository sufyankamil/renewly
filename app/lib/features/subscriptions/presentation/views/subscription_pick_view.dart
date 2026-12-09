import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/theme/app_colors.dart';
import 'package:renewly/features/subscriptions/domain/service_catalog.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_pick_view_model.dart';
import 'package:renewly/features/subscriptions/presentation/widgets/service_avatar.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';
import 'package:renewly/shared/widgets/section_header.dart';

/// Pick a service to subscribe to, or start a custom one (`s-sub-pick`).
class SubscriptionPickView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(subscriptionPickViewModelProvider);
    final viewModel = ref.read(subscriptionPickViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.subPickTitle)),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.page, AppSpace.sm, AppSpace.page, 0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: l10n.subPickSearchHint,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: viewModel.search,
              ),
            ),
            if (state.query.trim().isEmpty)
              SectionHeader(
                l10n.subPickPopular,
                padding: const EdgeInsets.fromLTRB(AppSpace.page, AppSpace.lg, AppSpace.page, 0),
              ),
            Expanded(
              child: state.services.isEmpty
                  ? Center(child: Text(l10n.subPickNoMatch))
                  : GridView.extent(
                      maxCrossAxisExtent: 140,
                      childAspectRatio: 0.8,
                      padding: const EdgeInsets.all(AppSpace.page),
                      mainAxisSpacing: AppSpace.md,
                      crossAxisSpacing: AppSpace.md,
                      children: [
                        for (final service in state.services) _ServiceTile(service: service),
                      ],
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.page, 0, AppSpace.page, AppSpace.lg),
              child: OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.subscriptionForm(null)),
                icon: const Icon(Icons.add),
                label: Text(l10n.subPickCustom),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const new({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.subscriptionForm(service.key)),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ServiceAvatar(name: service.name, radius: 24),
              const SizedBox(height: AppSpace.sm),
              Flexible(
                child: Text(
                  service.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

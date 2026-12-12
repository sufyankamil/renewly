import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_routes.dart';
import 'package:renewly/core/utils/money.dart';
import 'package:renewly/features/family/presentation/widgets/family_widgets.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_form_state.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_form_view_model.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// Subscription form (`s-sub-form`). [serviceKey] pre-fills a new catalogue subscription;
/// null is a custom one. With [original] it edits that saved subscription instead.
class SubscriptionFormView extends ConsumerStatefulWidget {
  const new({this.serviceKey, this.original, super.key});

  final String? serviceKey;
  final Subscription? original;

  @override
  ConsumerState<SubscriptionFormView> createState() => _SubscriptionFormViewState();
}

class _SubscriptionFormViewState extends ConsumerState<SubscriptionFormView> {
  // Text controllers are View-only: they push every change to the ViewModel, which owns the
  // values.
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late final TextEditingController _cycleDays;
  late final TextEditingController _paymentLabel;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(
      subscriptionFormViewModelProvider(widget.serviceKey, original: widget.original),
    );
    _name = TextEditingController(text: initial.name);
    _amount = TextEditingController(text: initial.amountText);
    _cycleDays = TextEditingController(text: initial.cycleDaysText);
    _paymentLabel = TextEditingController(text: initial.paymentLabel);
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _cycleDays.dispose();
    _paymentLabel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = subscriptionFormViewModelProvider(
      widget.serviceKey,
      original: widget.original,
    );
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final errors = state.visibleErrors;
    final dateFormat = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    final textTheme = Theme.of(context).textTheme;

    Future<DateTime?> pickDate(DateTime initial) {
      final now = DateTime.now();
      return showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(now.year - 1),
        lastDate: DateTime(now.year + 10),
      );
    }

    Future<void> save() async {
      final id = await viewModel.save();
      if (id == null || !context.mounted) return;
      final name = state.name.trim();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.isEditing ? l10n.subFormUpdated(name) : l10n.subFormSaved(name)),
        ),
      );
      if (state.isEditing && context.canPop()) {
        // Back to the detail screen, which already shows the change.
        context.pop();
      } else {
        // Replaces the add flow (picker and form) with the new subscription, over whichever
        // tab it was started from.
        final router = GoRouter.of(context);
        while (router.canPop()) {
          router.pop();
        }
        unawaited(router.push(AppRoutes.subscriptionDetail(id)));
      }
    }

    final currencies = {state.currency, ...commonCurrencies}.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.isEditing
              ? l10n.subFormEditTitle
              : state.isCatalogService
              ? state.name
              : l10n.subFormCustomTitle,
        ),
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          if (!state.isCatalogService) ...[
            TextField(
              controller: _name,
              onChanged: viewModel.setName,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.subFormName,
                hintText: l10n.subFormNameHint,
                errorText: errors.contains(SubscriptionFormError.nameRequired)
                    ? l10n.subFormNameError
                    : null,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _amount,
                  onChanged: viewModel.setAmount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: l10n.subFormAmount,
                    hintText: formatAmountMinor(0, state.currency),
                    errorText: errors.contains(SubscriptionFormError.amountInvalid)
                        ? l10n.subFormAmountError
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 116,
                child: DropdownButtonFormField<String>(
                  initialValue: state.currency,
                  decoration: InputDecoration(labelText: l10n.subFormCurrency),
                  isExpanded: true,
                  // The menu shows each symbol; the closed field keeps to the code.
                  selectedItemBuilder: (context) => [
                    for (final code in currencies) Text(code, overflow: TextOverflow.ellipsis),
                  ],
                  items: [
                    for (final code in currencies)
                      DropdownMenuItem(value: code, child: Text(currencyLabel(code))),
                  ],
                  onChanged: (code) => code == null ? null : viewModel.setCurrency(code),
                ),
              ),
            ],
          ),
          _SectionLabel(l10n.subFormBillingCycle),
          SegmentedButton<BillingCycle>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: BillingCycle.weekly, label: Text(l10n.cycleWeekly)),
              ButtonSegment(value: BillingCycle.monthly, label: Text(l10n.cycleMonthly)),
              ButtonSegment(value: BillingCycle.yearly, label: Text(l10n.cycleYearly)),
              ButtonSegment(value: BillingCycle.custom, label: Text(l10n.cycleCustom)),
            ],
            selected: {state.billingCycle},
            onSelectionChanged: (selection) => viewModel.setBillingCycle(selection.single),
          ),
          if (state.billingCycle == BillingCycle.custom) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _cycleDays,
              onChanged: viewModel.setCycleDays,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.subFormCycleDays,
                suffixText: l10n.subFormCycleDaysSuffix,
                errorText: errors.contains(SubscriptionFormError.cycleDaysInvalid)
                    ? l10n.subFormCycleDaysError
                    : null,
              ),
            ),
          ],
          const SizedBox(height: 16),
          _DateField(
            label: l10n.subFormNextRenewal,
            value: dateFormat.format(state.nextRenewalOn),
            onTap: () async {
              final date = await pickDate(state.nextRenewalOn);
              if (date != null) viewModel.setNextRenewal(date);
            },
          ),
          _SectionLabel(l10n.subFormSubscribedVia),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (via, label) in [
                (SubscribedVia.appStore, l10n.viaAppStore),
                (SubscribedVia.playStore, l10n.viaPlayStore),
                (SubscribedVia.website, l10n.viaWebsite),
                (SubscribedVia.other, l10n.viaOther),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: state.subscribedVia == via,
                  onSelected: (_) => viewModel.setSubscribedVia(via),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _paymentLabel,
            onChanged: viewModel.setPaymentLabel,
            maxLength: 60,
            decoration: InputDecoration(
              labelText: l10n.subFormPaidWith,
              hintText: l10n.subFormPaidWithHint,
              helperText: l10n.subFormPaidWithHelper,
              helperMaxLines: 2,
              errorMaxLines: 2,
              errorText: errors.contains(SubscriptionFormError.unsafePaymentLabel)
                  ? l10n.subFormPaidWithError
                  : null,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.subFormFreeTrial),
            value: state.isTrial,
            onChanged: (value) => viewModel.setTrial(isTrial: value),
          ),
          if (state.isTrial)
            _DateField(
              label: l10n.subFormTrialEnds,
              value: state.trialEndsOn == null
                  ? l10n.subFormPickDate
                  : dateFormat.format(state.trialEndsOn!),
              errorText: errors.contains(SubscriptionFormError.trialEndRequired)
                  ? l10n.subFormTrialEndsError
                  : null,
              onTap: () async {
                final date = await pickDate(state.trialEndsOn ?? state.nextRenewalOn);
                if (date != null) viewModel.setTrialEnd(date);
              },
            ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.subFormRemindMe),
            subtitle: Text(state.isTrial ? l10n.subFormRemindTrial : l10n.subFormRemindRenewal),
            trailing: DropdownButton<int>(
              value: state.reminderOffsetDays,
              underline: const SizedBox.shrink(),
              items: [
                for (final days in {state.reminderOffsetDays, ...reminderOffsetChoices})
                  DropdownMenuItem(value: days, child: Text(l10n.daysBefore(days))),
              ],
              onChanged: (days) => days == null ? null : viewModel.setReminderOffset(days),
            ),
          ),
          if (state.inFamily)
            ShareWithFamilyTile(
              value: state.sharedWithFamily,
              hint: l10n.shareSubscriptionHint,
              onChanged: (on) => viewModel.setSharedWithFamily(on: on),
            ),
          if (state.submission.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.subFormSaveError,
                style: textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      // Lifted above the keyboard: the iOS number pad has no Done key to dismiss it.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
          child: FilledButton(
            onPressed: state.submission.isLoading ? null : save,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: state.submission.isLoading
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator())
                : Text(l10n.save),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge),
  );
}

/// A read-only field that opens a date picker.
class _DateField extends StatelessWidget {
  const new({required this.label, required this.value, required this.onTap, this.errorText});

  final String label;
  final String value;
  final String? errorText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            errorText: errorText,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          child: Text(value),
        ),
      ),
    );
  }
}

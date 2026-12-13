import 'package:material_ui/material_ui.dart';
import 'package:renewly/features/items/domain/document_type.dart';
import 'package:renewly/features/items/presentation/widgets/item_category_ui.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// How a document type is shown (ADR 0005).
extension DocumentTypeUi on DocumentType {
  String label(AppLocalizations l10n) => switch (this) {
    DocumentType.passport => l10n.docTypePassport,
    DocumentType.nationalId => l10n.docTypeNationalId,
    DocumentType.drivingLicence => l10n.docTypeDrivingLicence,
    DocumentType.carRegistration => l10n.docTypeCarRegistration,
    DocumentType.carInsurance => l10n.docTypeCarInsurance,
    DocumentType.healthInsurance => l10n.docTypeHealthInsurance,
  };

  IconData get icon => category.icon;
}

extension ChecklistStepUi on ChecklistStep {
  String label(AppLocalizations l10n) => switch (this) {
    ChecklistStep.currentDocument => l10n.checklistCurrentDocument,
    ChecklistStep.photo => l10n.checklistPhoto,
    ChecklistStep.applicationForm => l10n.checklistApplicationForm,
    ChecklistStep.fee => l10n.checklistFee,
    ChecklistStep.proofOfAddress => l10n.checklistProofOfAddress,
    ChecklistStep.validInsurance => l10n.checklistValidInsurance,
    ChecklistStep.vehicleInspection => l10n.checklistVehicleInspection,
    ChecklistStep.eyeTest => l10n.checklistEyeTest,
  };
}

extension HomeCountryUi on HomeCountry {
  String label(AppLocalizations l10n) => switch (this) {
    HomeCountry.unitedArabEmirates => l10n.countryUnitedArabEmirates,
    HomeCountry.saudiArabia => l10n.countrySaudiArabia,
    HomeCountry.other => l10n.countryOther,
  };
}

/// The label of a stored type key: its name, "Other type" for a key this version doesn't
/// know, or null for none.
String? docTypeLabel(String? key, AppLocalizations l10n) {
  if (key == null) return null;
  return DocumentType.fromWire(key)?.label(l10n) ?? l10n.docTypeUnknown;
}

/// The user's pick in [DocumentTypeSheet]: a type, or null for "No type".
typedef DocumentTypeChoice = ({DocumentType? type});

/// Bottom sheet to pick a document type (`s-review`): a search field, "No type", then
/// [types] filtered by the search. Each type shows its typical renewal time.
class DocumentTypeSheet extends StatefulWidget {
  const new({required this.types, required this.selected, super.key});

  final List<DocumentType> types;
  final String? selected;

  static Future<DocumentTypeChoice?> show(
    BuildContext context, {
    required List<DocumentType> types,
    required String? selected,
  }) => showModalBottomSheet<DocumentTypeChoice>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => DocumentTypeSheet(types: types, selected: selected),
  );

  @override
  State<DocumentTypeSheet> createState() => _DocumentTypeSheetState();
}

class _DocumentTypeSheetState extends State<DocumentTypeSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = _query.trim().toLowerCase();
    final matches = [
      for (final type in widget.types)
        if (query.isEmpty || type.label(l10n).toLowerCase().contains(query)) type,
    ];
    Widget? check(bool selected) => selected ? const Icon(Icons.check) : null;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(l10n.docFormDocType, style: Theme.of(context).textTheme.titleMedium),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.docTypeSearch,
                  ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.block),
                      title: Text(l10n.docTypeNone),
                      trailing: check(widget.selected == null),
                      onTap: () => Navigator.of(context).pop<DocumentTypeChoice>((type: null)),
                    ),
                    for (final type in matches)
                      ListTile(
                        leading: Icon(type.icon),
                        title: Text(type.label(l10n)),
                        subtitle: Text(l10n.docTypeLeadTime(type.leadTimeDays)),
                        trailing: check(widget.selected == type.wire),
                        onTap: () => Navigator.of(context).pop<DocumentTypeChoice>((type: type)),
                      ),
                    if (matches.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(l10n.docTypeNoMatch, textAlign: TextAlign.center),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

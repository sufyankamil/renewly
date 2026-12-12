import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/features/items/presentation/view_models/scan_pages_view_model.dart';
import 'package:renewly/features/items/presentation/widgets/scan_page_image.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// A document's scanned pages, full screen: swipe between pages, pinch to zoom.
class ScanPagesView extends ConsumerStatefulWidget {
  const new({required this.id, this.initialPage = 0, super.key});

  final String id;
  final int initialPage;

  @override
  ConsumerState<ScanPagesView> createState() => _ScanPagesViewState();
}

class _ScanPagesViewState extends ConsumerState<ScanPagesView> {
  late final PageController _controller = PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(scanPagesViewModelProvider(widget.id));
    final pages = state.value ?? const <String>[];
    final page = pages.isEmpty ? 0 : _page.clamp(0, pages.length - 1);

    // Dark around the page, like a photo viewer, so the scan stands out.
    return Theme(
      data: ThemeData(brightness: Brightness.dark, colorSchemeSeed: Colors.black),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Text(pages.isEmpty ? '' : l10n.scanPageLabel(page + 1, pages.length)),
        ),
        body: switch (state) {
          AsyncData() when pages.isNotEmpty => PageView.builder(
            controller: _controller,
            itemCount: pages.length,
            onPageChanged: (index) => setState(() => _page = index),
            itemBuilder: (context, index) => Semantics(
              image: true,
              label: l10n.scanPageLabel(index + 1, pages.length),
              child: InteractiveViewer(
                maxScale: 5,
                child: ScanPageImage(path: pages[index], fit: BoxFit.contain),
              ),
            ),
          ),
          AsyncData() || AsyncError() => Center(child: Text(l10n.scanPagesError)),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

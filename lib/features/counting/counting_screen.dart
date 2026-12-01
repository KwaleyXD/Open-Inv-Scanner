import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database/app_database.dart';
import '../../data/providers.dart';
import 'camera_scan_gate.dart';
import 'counting_providers.dart';
import 'hid_scanner_listener.dart';
import 'scan_feedback.dart';
import 'widgets/camera_scanner_panel.dart';
import 'widgets/count_filter_sheet.dart';
import 'widgets/count_item_card.dart';
import 'widgets/photo_scan_sheet.dart';
import 'widgets/quantity_dialog.dart';
import 'widgets/scan_error_banner.dart';

class CountingScreen extends ConsumerStatefulWidget {
  const CountingScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<CountingScreen> createState() => _CountingScreenState();
}

class _CountingScreenState extends ConsumerState<CountingScreen> {
  static const _highlightDuration = Duration(milliseconds: 1500);
  static const _bannerDuration = Duration(seconds: 6);

  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _scrollController = ScrollController();
  final _itemKeys = <int, GlobalKey>{};
  CameraScanGate _cameraScanGate = CameraScanGate();

  int? _highlightedId;
  Timer? _highlightTimer;
  String? _unknownCode;
  Timer? _bannerTimer;

  int get _orderId => widget.orderId;
  CountLineItemsDao get _dao => ref.read(appDatabaseProvider).countLineItemsDao;
  ScanFeedback get _feedback => ref.read(scanFeedbackProvider);

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _feedback.preload();
    });
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _bannerTimer?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Hardware scanner: tick on a match, loud beep and banner otherwise.
  Future<void> _onHardwareScan(String code) async {
    final line = await _dao.scanBarcode(_orderId, code);
    if (!mounted) return;
    if (line == null) {
      unawaited(_feedback.error());
      _showUnknownBanner(code);
      return;
    }
    unawaited(_feedback.success());
    _dismissUnknownBanner();
    await _reveal(line);
  }

  /// Live camera: no beep for unknown codes, just a short snackbar so the
  /// stream keeps running. Returns whether the code matched.
  Future<bool> _onCameraScan(String code) async {
    final line = await _dao.scanBarcode(_orderId, code);
    if (!mounted) return line != null;
    if (line == null) {
      unawaited(_feedback.notFoundSoft());
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Code not found: $code'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(milliseconds: 1500),
          ),
        );
      return false;
    }
    unawaited(_feedback.success());
    unawaited(_reveal(line));
    return true;
  }

  Future<void> _onPhotoBarcodes(List<String> codes) async {
    final counts = <String, int>{};
    for (final code in codes) {
      counts.update(code, (n) => n + 1, ifAbsent: () => 1);
    }
    final matches = await _dao.findLinesByBarcodes(_orderId, counts.keys);
    if (!mounted) return;
    final selected = await showPhotoScanSheet(
      context,
      counts: counts,
      matches: matches,
    );
    if (selected == null || selected.isEmpty) return;
    final updated = await _dao.scanBarcodes(_orderId, selected);
    if (!mounted || updated.isEmpty) return;
    unawaited(_feedback.success());
    final units = selected.values.fold(0, (a, b) => a + b);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Added $units ${units == 1 ? 'unit' : 'units'} to '
            '${updated.length} ${updated.length == 1 ? 'item' : 'items'}',
          ),
        ),
      );
    await _reveal(updated.first, notifyIfHidden: false);
  }

  void _showUnknownBanner(String code) {
    _bannerTimer?.cancel();
    _bannerTimer = Timer(_bannerDuration, _dismissUnknownBanner);
    setState(() => _unknownCode = code);
  }

  void _dismissUnknownBanner() {
    _bannerTimer?.cancel();
    if (mounted && _unknownCode != null) setState(() => _unknownCode = null);
  }

  /// Scrolls the matched card into view and highlights it briefly.
  Future<void> _reveal(CountLineItem line, {bool notifyIfHidden = true}) async {
    _highlightTimer?.cancel();
    _highlightTimer = Timer(_highlightDuration, () {
      if (mounted) setState(() => _highlightedId = null);
    });
    setState(() => _highlightedId = line.id);

    // Off-screen cards are not built yet, so jump near the estimated
    // position first and retry once the card exists.
    var listed = false;
    for (var attempt = 0; attempt < 5; attempt++) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final cardContext = _itemKeys[line.id]?.currentContext;
      if (cardContext != null && cardContext.mounted) {
        await Scrollable.ensureVisible(
          cardContext,
          alignment: 0.2,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        );
        return;
      }
      final list = ref.read(countingLineItemsProvider(_orderId)).value;
      final index = list?.indexWhere((i) => i.id == line.id) ?? -1;
      listed = index >= 0;
      if (listed && _scrollController.hasClients) {
        final pos = _scrollController.position;
        final perItem =
            (pos.maxScrollExtent + pos.viewportDimension) / list!.length;
        _scrollController.jumpTo(
          (perItem * index - pos.viewportDimension * 0.2).clamp(
            pos.minScrollExtent,
            pos.maxScrollExtent,
          ),
        );
      }
    }
    if (!listed && notifyIfHidden && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${line.sku}: ${line.actualQty} of ${line.expectedQty} '
              '(hidden by search or filters)',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  Future<void> _editQuantity(CountLineItem item) async {
    final qty = await showQuantityDialog(
      context,
      title: item.sku,
      initial: item.actualQty,
    );
    if (qty != null && qty != item.actualQty) {
      await _dao.setActualQty(item.id, qty);
    }
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(countingQueryProvider(_orderId).notifier).setSearch('');
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(scanModeProvider);
    final manualCamera =
        mode == ScanMode.camera &&
        ref.watch(cameraScanModeProvider) == CameraScanMode.manual;

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: manualCamera
          ? FloatingActionButton.large(
              tooltip: 'Tap to scan',
              backgroundColor: _cameraScanGate.isArmed
                  ? Theme.of(context).colorScheme.primary
                  : null,
              foregroundColor: _cameraScanGate.isArmed
                  ? Theme.of(context).colorScheme.onPrimary
                  : null,
              onPressed: () => setState(_cameraScanGate.arm),
              child: Icon(
                _cameraScanGate.isArmed
                    ? Icons.center_focus_strong
                    : Icons.qr_code_scanner,
              ),
            )
          : null,
      appBar: AppBar(
        centerTitle: true,
        title: SegmentedButton<ScanMode>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: ScanMode.scanner,
              icon: Icon(Icons.barcode_reader),
              label: Text('Scanner'),
            ),
            ButtonSegment(
              value: ScanMode.camera,
              icon: Icon(Icons.photo_camera_outlined),
              label: Text('Camera'),
            ),
          ],
          selected: {mode},
          onSelectionChanged: (s) {
            if (s.first != mode) _cameraScanGate = CameraScanGate();
            ref.read(scanModeProvider.notifier).set(s.first);
          },
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: _buildSubBar(context),
            ),
            // Not an ancestor of the search field, so typing a search is
            // never mistaken for a scan.
            Expanded(
              child: HidScannerListener(
                enabled: mode == ScanMode.scanner,
                onScan: _onHardwareScan,
                child: Column(
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      child: _unknownCode == null
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                              child: ScanErrorBanner(
                                barcode: _unknownCode!,
                                onDismiss: _dismissUnknownBanner,
                              ),
                            ),
                    ),
                    if (mode == ScanMode.camera)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: CameraScannerPanel(
                          gate: _cameraScanGate,
                          onGateChanged: () => setState(() {}),
                          onBarcode: _onCameraScan,
                          onPhotoBarcodes: _onPhotoBarcodes,
                        ),
                      ),
                    Expanded(child: _buildList(context, manualCamera)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubBar(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final query = ref.watch(countingQueryProvider(_orderId));
    final progress =
        ref.watch(countingProgressProvider(_orderId)).value ??
        CountProgress.empty;
    final searching = _searchFocus.hasFocus;

    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          Expanded(
            child: SearchBar(
              controller: _searchController,
              focusNode: _searchFocus,
              hintText: 'Search barcode, SKU, description',
              leading: const Icon(Icons.search),
              trailing: [
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close),
                    onPressed: _clearSearch,
                  ),
              ],
              constraints: const BoxConstraints(minHeight: 48, maxHeight: 48),
              elevation: const WidgetStatePropertyAll(0),
              backgroundColor: WidgetStatePropertyAll(
                scheme.surfaceContainerHigh,
              ),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 12),
              ),
              textInputAction: TextInputAction.search,
              onChanged: (text) {
                setState(() {});
                ref
                    .read(countingQueryProvider(_orderId).notifier)
                    .setSearch(text);
              },
              onSubmitted: (_) => _searchFocus.unfocus(),
            ),
          ),
          // The progress pill collapses while typing so the search can expand.
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            child: searching
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.38,
                      ),
                      child: Card(
                        margin: EdgeInsets.zero,
                        color: scheme.secondaryContainer,
                        shape: const StadiumBorder(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${progress.countedSkus} (${progress.totalSkus}) | '
                              '${progress.scannedUnits} (${progress.expectedUnits})',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onSecondaryContainer,
                              ),
                              semanticsLabel:
                                  '${progress.countedSkus} of '
                                  '${progress.totalSkus} SKUs counted, '
                                  '${progress.scannedUnits} of '
                                  '${progress.expectedUnits} units',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 8),
          Badge(
            isLabelVisible: query.hasFilters,
            smallSize: 10,
            child: IconButton.filledTonal(
              tooltip: 'Filter & sort',
              icon: const Icon(Icons.filter_list),
              onPressed: () => showCountFilterSheet(context, _orderId),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, bool manualCamera) {
    final items = ref.watch(countingLineItemsProvider(_orderId));
    final query = ref.watch(countingQueryProvider(_orderId));
    // Keep showing the previous list while a new query loads.
    final list = items.value;

    if (list == null) {
      return items.hasError
          ? Center(child: Text('Could not load items: ${items.error}'))
          : const Center(child: CircularProgressIndicator());
    }
    if (list.isEmpty) {
      final theme = Theme.of(context);
      final filtered = query.hasFilters || query.searchText != null;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              filtered ? 'No items match' : 'This count has no items',
              style: theme.textTheme.titleMedium,
            ),
            if (filtered) ...[
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: () {
                  _clearSearch();
                  ref
                      .read(countingQueryProvider(_orderId).notifier)
                      .clearFilters();
                },
                child: const Text('Clear search & filters'),
              ),
            ],
          ],
        ),
      );
    }
    return ListView.separated(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(16, 0, 16, manualCamera ? 120 : 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final item = list[i];
        return CountItemCard(
          key: _itemKeys.putIfAbsent(item.id, GlobalKey.new),
          item: item,
          highlighted: item.id == _highlightedId,
          onIncrement: () => _dao.adjustActualQty(item.id, 1),
          onDecrement: () => _dao.adjustActualQty(item.id, -1),
          onEditQuantity: () => _editQuantity(item),
        );
      },
    );
  }
}

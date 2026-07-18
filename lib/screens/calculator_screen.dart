// lib/screens/calculator_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/calculation_provider.dart';
import '../services/receipt_scanner_service.dart';
import '../widgets/animated_currency_text.dart';
import '../widgets/currency_input_formatter.dart';
import '../widgets/soft_card.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final TextEditingController _billController;
  late final TextEditingController _restaurantController;
  late final TextEditingController _manualTipController;
  late final TextEditingController _taxController;
  late final FocusNode _manualTipFocusNode;
  late final FocusNode _taxFocusNode;
  final List<int> _quickTips = const [10, 15, 18, 20, 25];
  final NumberFormat _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

  final _receiptScanner = ReceiptScannerService();
  bool _isScanning = false;

  ScrollPhysics _platformScrollPhysics(BuildContext context) {
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.iOS) {
      return const BouncingScrollPhysics();
    }
    return const ClampingScrollPhysics();
  }

  @override
  void initState() {
    super.initState();
    _billController = TextEditingController();
    _restaurantController = TextEditingController();
    _manualTipController = TextEditingController();
    _taxController = TextEditingController();
    _manualTipFocusNode = FocusNode();
    _taxFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _billController.dispose();
    _restaurantController.dispose();
    _manualTipController.dispose();
    _taxController.dispose();
    _manualTipFocusNode.dispose();
    _taxFocusNode.dispose();
    _receiptScanner.dispose();
    super.dispose();
  }

  Future<void> _scanReceipt(ImageSource source) async {
    final provider = context.read<CalculationProvider>();
    setState(() => _isScanning = true);

    try {
      final result = await _receiptScanner.scanReceipt(source: source);
      if (result == null || !mounted) return;

      if (!result.hasData) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not find amounts on this receipt. Try again with a clearer photo.')),
          );
        }
        return;
      }

      final amount = result.total ?? result.subtotal ?? 0;
      if (amount > 0) {
        provider.setBillAmount(amount);
        _billController.text = amount.toStringAsFixed(2);
      }

      if (result.tax != null && result.tax! > 0) {
        provider.setTaxAmount(result.tax!);
        provider.toggleExcludeTax(true);
        _taxController.text = result.tax!.toStringAsFixed(2);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Found bill total: ${_currency.format(amount)}'
                '${result.tax != null ? ' (tax: ${_currency.format(result.tax!)})' : ''}'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error scanning receipt. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  void _showScanOptions() {
    if (!_receiptScanner.isSupported) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Receipt scanning is only available on mobile devices (Android/iOS).'),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Scan Receipt',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.camera_alt, color: Theme.of(context).colorScheme.primary),
                  ),
                  title: const Text('Take Photo', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Use your camera to scan a receipt'),
                  onTap: () {
                    Navigator.pop(context);
                    _scanReceipt(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.photo_library, color: Theme.of(context).colorScheme.primary),
                  ),
                  title: const Text('Choose from Gallery', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Pick a receipt photo from your gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    _scanReceipt(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CalculationProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    if (!_manualTipFocusNode.hasFocus) {
      final manualTip = provider.manualTipAmount;
      final text = manualTip == null
          ? ''
          : manualTip.toStringAsFixed(2).replaceFirst(RegExp(r'([.]00)$'), '');
      if (_manualTipController.text != text) {
        _manualTipController.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
    }
    if (_restaurantController.text != provider.restaurantName) {
      final name = provider.restaurantName;
      _restaurantController.value = TextEditingValue(
        text: name,
        selection: TextSelection.collapsed(offset: name.length),
      );
    }
    if (!_taxFocusNode.hasFocus) {
      final tax = provider.taxAmount;
      final text = tax <= 0 ? '' : tax.toStringAsFixed(2).replaceFirst(RegExp(r'([.]00)$'), '');
      if (_taxController.text != text) {
        _taxController.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.0, -0.3),
          radius: 1.2,
          colors: [
            Color(0xFF0f1b2d),
            Color(0xFF0a1220),
            Color(0xFF060d17),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth > 430 ? 430 : constraints.maxWidth,
                ),
                child: SingleChildScrollView(
                  physics: _platformScrollPhysics(context),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EzeeTips',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                              height: 1.1,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Split bills the easy way',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                              letterSpacing: 0.1,
                            ),
                      ),
                      const SizedBox(height: 24),

                      // ── Bill Amount Card ──
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.receipt_long,
                                    size: 20,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Bill Amount',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.1,
                                      ),
                                ),
                                const Spacer(),
                                // ── Scan Receipt Button ──
                                _isScanning
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : IconButton(
                                        onPressed: _showScanOptions,
                                        tooltip: 'Scan receipt',
                                        style: IconButton.styleFrom(
                                          backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                        ),
                                        icon: Icon(
                                          Icons.document_scanner_outlined,
                                          size: 20,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _restaurantController,
                              textInputAction: TextInputAction.next,
                              keyboardType: TextInputType.name,
                              textCapitalization: TextCapitalization.words,
                              autocorrect: true,
                              enableSuggestions: true,
                              maxLength: 40,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.storefront_outlined),
                                labelText: 'Restaurant (optional)',
                                hintText: 'Add a name',
                                counterText: '',
                              ),
                              onChanged: provider.setRestaurantName,
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _billController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textInputAction: TextInputAction.done,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                CurrencyInputFormatter(),
                              ],
                              decoration: const InputDecoration(
                                prefixText: '\$ ',
                                hintText: '0.00',
                              ),
                              onChanged: (value) {
                                final parsed = double.tryParse(value.trim()) ?? 0;
                                provider.setBillAmount(parsed);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // ── Tax Exclusion Card ──
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.receipt_outlined,
                                      size: 20,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Exclude Tax',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.1,
                                        ),
                                  ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  'Tip on pre-tax amount',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
                                      ),
                                ),
                              ),
                              value: provider.excludeTax,
                              onChanged: provider.toggleExcludeTax,
                            ),
                            if (provider.excludeTax) ...[
                              const SizedBox(height: 12),
                              TextField(
                                controller: _taxController,
                                focusNode: _taxFocusNode,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                textInputAction: TextInputAction.done,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                  CurrencyInputFormatter(),
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Tax amount',
                                  prefixText: '\$ ',
                                  hintText: '0.00',
                                ),
                                onChanged: (value) {
                                  final parsed = double.tryParse(value.trim()) ?? 0;
                                  provider.setTaxAmount(parsed);
                                },
                              ),
                              if (provider.taxAmount > 0 && provider.billAmount > 0)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    'Tip calculated on ${_currency.format(provider.billAmount - provider.taxAmount)} (pre-tax)',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // ── Tip Card ──
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        Icons.volunteer_activism,
                                        size: 20,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Tip',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.1,
                                          ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    provider.isManualTipEnabled
                                        ? _currency.format(provider.manualTipAmount ?? 0)
                                        : '${provider.tipPercent.toStringAsFixed(0)}%',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.2,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _manualTipController,
                              focusNode: _manualTipFocusNode,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textInputAction: TextInputAction.done,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                CurrencyInputFormatter(),
                              ],
                              decoration: InputDecoration(
                                labelText: 'Manual tip amount',
                                prefixText: '\$ ',
                                hintText: '0.00',
                                suffixIcon: provider.isManualTipEnabled
                                    ? IconButton(
                                        tooltip: 'Use tip percentage',
                                        icon: const Icon(Icons.close),
                                        onPressed: () => provider.setManualTipAmount(null),
                                      )
                                    : null,
                              ),
                              onChanged: (value) {
                                final trimmed = value.trim();
                                if (trimmed.isEmpty) {
                                  provider.setManualTipAmount(null);
                                  return;
                                }
                                final parsed = double.tryParse(trimmed);
                                if (parsed != null) {
                                  provider.setManualTipAmount(parsed);
                                }
                              },
                            ),
                            const SizedBox(height: 8),
                            IgnorePointer(
                              ignoring: provider.isManualTipEnabled,
                              child: Opacity(
                                opacity: provider.isManualTipEnabled ? 0.45 : 1,
                                child: Column(
                                  children: [
                                    Slider(
                                      min: 0,
                                      max: 30,
                                      divisions: 30,
                                      value: provider.tipPercent,
                                      label: '${provider.tipPercent.round()}%',
                                      onChanged: provider.setTipPercent,
                                    ),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: _quickTips.map((percent) {
                                        final selected = provider.tipPercent.round() == percent;
                                        return ChoiceChip(
                                          label: Text('$percent%'),
                                          selected: selected,
                                          onSelected: (_) => provider.setQuickTip(percent),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Round total'),
                              subtitle: const Text('Round to nearest whole dollar'),
                              value: provider.roundTotal,
                              onChanged: provider.toggleRoundTotal,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // ── Split Card ──
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.people,
                                    size: 20,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Split',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.1,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                _stepperButton(
                                  context: context,
                                  icon: Icons.remove,
                                  onTap: provider.decrementPeople,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${provider.peopleCount} ${provider.peopleCount == 1 ? 'person' : 'people'}',
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                _stepperButton(
                                  context: context,
                                  icon: Icons.add,
                                  onTap: provider.incrementPeople,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // ── Summary Card ──
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colorScheme.primary.withValues(alpha: 0.08),
                              colorScheme.primary.withValues(alpha: 0.04),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: colorScheme.primary.withValues(alpha: 0.15),
                            width: 1.5,
                          ),
                        ),
                        child: SoftCard(
                          child: Column(
                            children: [
                              _summaryRow(context, 'Tip amount', provider.tipAmount),
                              const SizedBox(height: 10),
                              _summaryRow(context, 'Total with tip', provider.total),
                              const Divider(height: 24),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Per person',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.1,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Split between ${provider.peopleCount}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.color
                                                  ?.withValues(alpha: 0.5),
                                            ),
                                      ),
                                    ],
                                  ),
                                  AnimatedCurrencyText(
                                    value: provider.perPersonAmount,
                                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.w900,
                                          color: colorScheme.primary,
                                          letterSpacing: -0.5,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── Action Buttons ──
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: provider.canSave && !provider.isBusy
                                  ? () => provider.saveCurrentCalculation()
                                  : null,
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              icon: const Icon(Icons.bookmark_add_outlined, size: 20),
                              label: Text(
                                provider.isBusy ? 'Saving...' : 'Save',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                provider.reset();
                                _billController.clear();
                                _restaurantController.clear();
                                _manualTipController.clear();
                                _taxController.clear();
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              icon: const Icon(Icons.refresh_rounded, size: 20),
                              label: const Text(
                                'Reset',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _summaryRow(BuildContext context, String label, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        AnimatedCurrencyText(
          value: value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _stepperButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 24,
        ),
      ),
    );
  }
}

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/bill_splitter_controller.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/glass_styles.dart';
import '../models/saved_bill.dart';
import '../services/firestore_bills_service.dart';
import 'saved_bills_screen.dart';

class BillSplitterScreen extends StatefulWidget {
  const BillSplitterScreen({super.key});

  @override
  State<BillSplitterScreen> createState() => _BillSplitterScreenState();
}

class _BillSplitterScreenState extends State<BillSplitterScreen> {
  final BillSplitterController _controller = BillSplitterController(
    billsService: FirestoreBillsService(),
  );
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _billController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _controller.loadBills();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _billController.dispose();
    _nameController.dispose();
    _amountController.dispose();
    _controller.dispose();
    super.dispose();
  }

  String _formatDateLabel(DateTime date) {
    final now = DateTime.now();
    final isToday =
        now.year == date.year && now.month == date.month && now.day == date.day;
    if (isToday) return 'اليوم';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _pickBillDate() async {
    HapticFeedback.lightImpact();
    final picked = await showDatePicker(
      context: context,
      initialDate: _controller.billDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: AppTheme.deepOrange,
                onPrimary: Colors.white,
                surface: AppTheme.slateSurface,
                onSurface: AppTheme.textPrimary,
              ),
            ),
            child: child!,
          ),
        );
      },
    );
    if (picked != null && mounted) {
      _controller.setBillDate(picked);
    }
  }

  void _openSavedBills() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SavedBillsScreen(
          controller: _controller,
          onSelectBill: (SavedBill bill) {
            _controller.loadBillIntoEditor(bill);
            _titleController.text = bill.title;
            _billController.text = bill.totalBill.toStringAsFixed(2);
          },
        ),
      ),
    );
  }

  void _showAddCustomItemSheet() {
    _nameController.clear();
    _amountController.clear();
    HapticFeedback.lightImpact();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: RepaintBoundary(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 28),
                    decoration: BoxDecoration(
                      color: AppTheme.slateSurface.withValues(alpha: 0.94),
                      border: const Border(
                        top: BorderSide(color: AppTheme.slateBorder),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'إضافة شخص / طلب خاص',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'رح يتم خصم هذا المبلغ من الفاتورة الكلية وما يدخل بالقسمة.',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'الاسم',
                            hintText: 'مثال: أحمد',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'المبلغ',
                            hintText: '0.00',
                            prefixIcon: Icon(Icons.payments_outlined),
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.deepOrange,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                GlassStyles.inputRadius,
                              ),
                            ),
                          ),
                          onPressed: () {
                            final amount =
                                double.tryParse(_amountController.text.trim()) ??
                                    0.0;
                            if (amount > 0) {
                              HapticFeedback.lightImpact();
                              _controller.addCustomItem(
                                _nameController.text,
                                amount,
                              );
                              Navigator.pop(ctx);
                            }
                          },
                          child: const Text(
                            'خصم من الفاتورة',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleSplitAndSave() async {
    if (_isSubmitting ||
        _controller.totalBill <= 0 ||
        _controller.isDeductionExceeded) {
      return;
    }

    setState(() => _isSubmitting = true);
    HapticFeedback.mediumImpact();
    FocusScope.of(context).unfocus();

    try {
      await _controller.calculateAndSaveSplit();
      if (!mounted) return;
      final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
      final billLabel = _controller.billTitle.trim().isEmpty
          ? 'الفاتورة'
          : _controller.billTitle.trim();

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.fromLTRB(16, 0, 16, 94 + bottomInset),
            backgroundColor: AppTheme.slateSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(GlassStyles.inputRadius),
              side: const BorderSide(color: AppTheme.slateBorder),
            ),
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppTheme.deepOrangeAccent,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'تم حفظ "$billLabel" ضمن فواتيرك',
                    style: const TextStyle(color: AppTheme.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.fromLTRB(16, 0, 16, 94 + bottomInset),
            backgroundColor: AppTheme.slateSurface,
            content: Text('تعذّر الحفظ في Firebase: $e'),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.7, -0.8),
                  radius: 1.4,
                  colors: [
                    AppTheme.deepOrange.withValues(alpha: 0.22),
                    AppTheme.slateBackground,
                  ],
                ),
              ),
            ),
            SafeArea(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  return ListView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      16,
                      14,
                      16,
                      116 + bottomInset,
                    ),
                    children: [
                      Row(
                        textDirection: TextDirection.ltr,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            onPressed: _openSavedBills,
                            style: TextButton.styleFrom(
                              backgroundColor: AppTheme.slateSurface.withValues(
                                alpha: 0.82,
                              ),
                              foregroundColor: AppTheme.textPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  GlassStyles.pillRadius,
                                ),
                                side: const BorderSide(
                                  color: AppTheme.slateBorder,
                                ),
                              ),
                            ),
                            icon: const Icon(
                              Icons.receipt_long_rounded,
                              size: 18,
                              color: AppTheme.deepOrangeAccent,
                            ),
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'فواتير',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                if (_controller.savedBills.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.deepOrange,
                                      borderRadius: BorderRadius.circular(
                                        GlassStyles.pillRadius,
                                      ),
                                    ),
                                    child: Text(
                                      '${_controller.savedBills.length}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'مقسّم الفاتورة',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(
                                'تقسيم عادل مع خصم الطلبات الخاصة',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      RepaintBoundary(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            GlassStyles.cardRadius,
                          ),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: GlassStyles.bentoGlassDecoration(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'مرجع الفاتورة',
                                        style: TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: _pickBillDate,
                                        borderRadius: BorderRadius.circular(
                                          GlassStyles.pillRadius,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(
                                              alpha: 0.18,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              GlassStyles.pillRadius,
                                            ),
                                            border: Border.all(
                                              color: AppTheme.slateBorder,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.calendar_today_rounded,
                                                size: 13,
                                                color: AppTheme.deepOrangeAccent,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                _formatDateLabel(
                                                  _controller.billDate,
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  fontFeatures: [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _titleController,
                                    onChanged: _controller.setBillTitle,
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      hintText:
                                      'عشاء عمل، طلعة شباب، أو اسم المكان',
                                      prefixIcon: Icon(
                                        Icons.bookmark_border_rounded,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'إجمالي الفاتورة',
                                    style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _billController,
                                    onChanged: _controller.setTotalBill,
                                    keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: '0.00',
                                      suffixText: 'د.أ',
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'عدد المشاركين بالباقي',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton.filledTonal(
                                            onPressed:
                                            _controller.decrementPeople,
                                            icon: const Icon(Icons.remove),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                            ),
                                            child: Text(
                                              '${_controller.sharedPeopleCount}',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                fontFeatures: [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ),
                                          IconButton.filledTonal(
                                            style: IconButton.styleFrom(
                                              backgroundColor: AppTheme.deepOrange
                                                  .withValues(alpha: 0.28),
                                            ),
                                            onPressed:
                                            _controller.incrementPeople,
                                            icon: const Icon(Icons.add),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'أشخاص مستثنين (طلب خاص)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _showAddCustomItemSheet,
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: AppTheme.deepOrangeAccent,
                            ),
                            label: const Text(
                              'إضافة',
                              style: TextStyle(
                                color: AppTheme.deepOrangeAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_controller.customItems.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: GlassStyles.bentoGlassDecoration(),
                          child: const Text(
                            'لا يوجد طلبات خاصة. اضغط "إضافة" لخصم مبلغ شخص محدد.',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _controller.customItems.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = _controller.customItems[index];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: GlassStyles.bentoGlassDecoration(),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.person,
                                    color: AppTheme.deepOrangeAccent,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${item.amount.toStringAsFixed(2)} د.أ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        _controller.removeCustomItem(item.id),
                                    icon: const Icon(
                                      Icons.close,
                                      size: 18,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      if (_controller.isDeductionExceeded) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'تنبيه: مجموع الخصومات أكبر من قيمة الفاتورة!',
                          style: TextStyle(
                            color: Colors.amberAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (_controller.hasCalculated) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: GlassStyles.bentoGlassDecoration(
                            isHighlighted: true,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _controller.billTitle.trim().isEmpty
                                    ? 'النتيجة النهائية'
                                    : 'النتيجة — ${_controller.billTitle.trim()}',
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'حصة كل شخص: ${_controller.perPersonShare.toStringAsFixed(2)} د.أ',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'المتبقي بعد خصم ${_controller.totalCustomDeductions.toStringAsFixed(2)} د.أ هو ${_controller.remainingBill.toStringAsFixed(2)} د.أ مقسّمة على ${_controller.sharedPeopleCount} أشخاص.',
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16 + bottomInset,
              child: RepaintBoundary(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(GlassStyles.pillRadius),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.slateSurface.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(
                          GlassStyles.pillRadius,
                        ),
                        border: Border.all(color: AppTheme.slateBorder),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: _isSubmitting
                                ? null
                                : () {
                              _titleController.clear();
                              _billController.clear();
                              _controller.reset();
                            },
                            icon: const Icon(Icons.refresh),
                            tooltip: 'إعادة ضبط',
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.deepOrange,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    GlassStyles.pillRadius,
                                  ),
                                ),
                              ),
                              onPressed:
                              _isSubmitting ? null : _handleSplitAndSave,
                              child: _isSubmitting
                                  ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                                  : const Text(
                                'قسّم واحفظ الفاتورة',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
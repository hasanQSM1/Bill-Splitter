import 'package:flutter/material.dart';
import '../controllers/bill_splitter_controller.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/glass_styles.dart';
import '../models/saved_bill.dart';

class SavedBillsScreen extends StatelessWidget {
  final BillSplitterController controller;
  final void Function(SavedBill bill) onSelectBill;

  const SavedBillsScreen({
    super.key,
    required this.controller,
    required this.onSelectBill,
  });

  String _formatBillDate(DateTime date) {
    final now = DateTime.now();
    final isToday =
        now.year == date.year && now.month == date.month && now.day == date.day;
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final formatted = '$day/$month/${date.year}';
    return isToday ? 'اليوم • $formatted' : formatted;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppTheme.slateBackground,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'فواتيري',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            if (controller.isLoadingBills) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.deepOrangeAccent,
                ),
              );
            }

            final bills = controller.savedBills;
            if (bills.isEmpty) {
              return const Center(
                child: Text(
                  'لا يوجد فواتير محفوظة بعد.\nقسّم فاتورة ورح تنحفظ هون تلقائياً.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: bills.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final bill = bills[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(GlassStyles.cardRadius),
                  onTap: () {
                    onSelectBill(bill);
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: GlassStyles.bentoGlassDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bill.title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_rounded,
                                        size: 12,
                                        color: AppTheme.textSecondary,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        _formatBillDate(bill.createdAt),
                                        style: const TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${bill.totalBill.toStringAsFixed(2)} د.أ',
                              style: const TextStyle(
                                color: AppTheme.deepOrangeAccent,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  controller.deleteSavedBill(bill.id),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'حصة الفرد: ${bill.perPersonShare.toStringAsFixed(2)} د.أ  •  المشاركون: ${bill.sharedPeopleCount}',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (bill.customItems.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: bill.customItems
                                .map(
                                  (item) => Chip(
                                backgroundColor: AppTheme.deepOrange
                                    .withValues(alpha: 0.18),
                                side: BorderSide(
                                  color: AppTheme.deepOrange
                                      .withValues(alpha: 0.45),
                                ),
                                label: Text(
                                  '${item.name}: ${item.amount.toStringAsFixed(2)} د.أ',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            )
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/loan.dart';
import '../utils/helpers.dart';

class LoanCard extends StatelessWidget {
  final Loan loan;
  final bool isMine;
  final bool isBusy;
  final VoidCallback onMarkReturned;
  final VoidCallback onDelete;

  const LoanCard({
    super.key,
    required this.loan,
    required this.isMine,
    required this.isBusy,
    required this.onMarkReturned,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor =
        loan.isReturned ? AppColors.success : AppColors.warning;
    final bookTitle = loan.book?.judul ?? 'Buku #${loan.bookId}';
    final borrowerName = isMine
        ? 'Milik Saya'
        : (loan.user?.name.isNotEmpty == true
            ? loan.user!.name
            : 'User #${loan.userId}');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  loan.isReturned
                      ? Icons.check_circle_rounded
                      : Icons.auto_stories_rounded,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bookTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _Badge(
                          text: loan.status,
                          bgColor: statusColor.withValues(alpha: 0.14),
                          textColor: statusColor,
                        ),
                        _Badge(
                          text: borrowerName,
                          bgColor: (isMine
                                  ? AppColors.primary
                                  : Colors.blueGrey)
                              .withValues(alpha: 0.14),
                          textColor:
                              isMine ? AppColors.primary : Colors.blueGrey,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 22),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 14, color: AppColors.textGrey),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Pinjam: ${formatTanggalRingkas(loan.tanggalPinjam)}  •  Kembali: ${formatTanggalRingkas(loan.tanggalKembali)}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textGrey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!loan.isReturned)
                FilledButton.tonalIcon(
                  onPressed: isBusy ? null : onMarkReturned,
                  icon: const Icon(Icons.assignment_return_rounded, size: 18),
                  label: const Text('Kembalikan'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    foregroundColor: AppColors.primary,
                  ),
                ),
              OutlinedButton.icon(
                onPressed: isBusy ? null : onDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Hapus'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: BorderSide(
                    color: AppColors.danger.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color bgColor;
  final Color textColor;

  const _Badge({
    required this.text,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

import '../../design_system/molecules/payment_row.dart';

/// One row of the payment history (frame 604:1849).
///
/// The status x offset is per row: the exported cells start at different
/// positions because the statuses have different widths, so the number belongs
/// to the data, not to the widget.
class Payment {
  const Payment({required this.date, required this.plan, required this.amount,
      required this.status, required this.statusLeft, this.tone = PaymentTone.pending});
  final String date;
  final String plan;
  final String amount;
  final String status;
  final double statusLeft;
  final PaymentTone tone;
}

/// Fixtures of the exported frame until the billing API exists.
const paymentHistory = <Payment>[
  Payment(date: '01/05/2026', plan: 'Шаг за шагом', amount: '27 BYN',
      status: 'В обработке', statusLeft: 192),
  Payment(date: '01/04/2026', plan: 'Шаг за шагом', amount: '27 BYN',
      status: 'Подтвержден', statusLeft: 176, tone: PaymentTone.confirmed),
  Payment(date: '01/04/2026', plan: 'Шаг за шагом', amount: '27 BYN',
      status: 'Отклонен', statusLeft: 231, tone: PaymentTone.declined),
  Payment(date: '01/03/2026', plan: 'Шаг за шагом', amount: '27 BYN',
      status: 'Подтвержден', statusLeft: 176, tone: PaymentTone.confirmed),
  Payment(date: '01/02/2026', plan: 'Шаг за шагом', amount: '27 BYN',
      status: 'Подтвержден', statusLeft: 176, tone: PaymentTone.confirmed),
];

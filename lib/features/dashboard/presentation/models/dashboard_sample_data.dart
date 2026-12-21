import 'package:material_ui/material_ui.dart';

/// Transaction type used for Phase 2 Dashboard sample data.
enum SampleTransactionType { income, expense, investment }

/// Monthly financial summary figures stored in integer paise.
class DashboardSummaryData {
  const DashboardSummaryData({
    required this.monthLabel,
    required this.availableBalancePaise,
    required this.incomePaise,
    required this.expensePaise,
    required this.investmentPaise,
  });

  final String monthLabel;
  final int availableBalancePaise;
  final int incomePaise;
  final int expensePaise;
  final int investmentPaise;
}

/// Category spending item for the monthly spending overview.
class SpendingCategoryData {
  const SpendingCategoryData({
    required this.name,
    required this.amountPaise,
    required this.share,
  });

  final String name;
  final int amountPaise;
  final double share;
}

/// Recent transaction item for the Phase 2 Dashboard list.
class RecentTransactionData {
  const RecentTransactionData({
    required this.title,
    required this.category,
    required this.dateLabel,
    required this.amountPaise,
    required this.type,
    required this.icon,
  });

  final String title;
  final String category;
  final String dateLabel;
  final int amountPaise;
  final SampleTransactionType type;
  final IconData icon;
}

/// Static sample data for Phase 2 Dashboard UI preview.
class DashboardSampleData {
  const DashboardSampleData._();

  static const DashboardSummaryData summary = DashboardSummaryData(
    monthLabel: 'December 2026',
    availableBalancePaise: 1450000, // ₹14,500
    incomePaise: 3200000, // ₹32,000
    expensePaise: 1250000, // ₹12,500
    investmentPaise: 500000, // ₹5,000
  );

  static const List<SpendingCategoryData> spendingOverview = [
    SpendingCategoryData(
      name: 'Rent',
      amountPaise: 600000, // ₹6,000
      share: 0.48,
    ),
    SpendingCategoryData(
      name: 'Food',
      amountPaise: 350000, // ₹3,500
      share: 0.28,
    ),
    SpendingCategoryData(
      name: 'Transport',
      amountPaise: 180000, // ₹1,800
      share: 0.14,
    ),
    SpendingCategoryData(
      name: 'Other',
      amountPaise: 120000, // ₹1,200
      share: 0.10,
    ),
  ];

  static const List<RecentTransactionData> recentTransactions = [
    RecentTransactionData(
      title: 'Pocket Money',
      category: 'Income',
      dateLabel: '20 Dec',
      amountPaise: 1500000,
      type: SampleTransactionType.income,
      icon: Icons.arrow_downward_rounded,
    ),
    RecentTransactionData(
      title: 'Lunch & Groceries',
      category: 'Food',
      dateLabel: '19 Dec',
      amountPaise: -45000,
      type: SampleTransactionType.expense,
      icon: Icons.restaurant_outlined,
    ),
    RecentTransactionData(
      title: 'Index Fund SIP',
      category: 'Investment',
      dateLabel: '18 Dec',
      amountPaise: -500000,
      type: SampleTransactionType.investment,
      icon: Icons.trending_up_rounded,
    ),
    RecentTransactionData(
      title: 'Metro Card Recharge',
      category: 'Transport',
      dateLabel: '17 Dec',
      amountPaise: -60000,
      type: SampleTransactionType.expense,
      icon: Icons.directions_transit_outlined,
    ),
    RecentTransactionData(
      title: 'Hostel Rent',
      category: 'Rent',
      dateLabel: '15 Dec',
      amountPaise: -600000,
      type: SampleTransactionType.expense,
      icon: Icons.home_outlined,
    ),
  ];
}

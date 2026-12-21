import '../models/account_model.dart';
import '../models/category_model.dart';
import '../repositories/account_repository.dart';
import '../repositories/category_repository.dart';

/// Seeds default categories and payment accounts idempotently.
class DefaultDataSeeder {
  const DefaultDataSeeder({
    required this.categoryRepository,
    required this.accountRepository,
  });

  final CategoryRepository categoryRepository;
  final AccountRepository accountRepository;

  static const List<String> defaultIncomeSources = [
    "Parents' pocket money",
    'Scholarship',
    'Internship',
    'Part-time',
    'Other',
  ];

  static const List<String> defaultExpenseCategories = [
    'Food',
    'Water',
    'Entertainment',
    'Rent',
    'Transport',
    'Shopping',
    'Education',
    'Personal Care',
    'Other',
  ];

  static const List<String> defaultInvestmentTypes = [
    'Mutual Funds',
    'Stocks',
    'Gold',
    'Silver',
    'Fixed Deposits',
    'Other',
  ];

  Future<void> seedIncomeDefaultsIfEmpty() async {
    await _seedCategoriesIfEmpty(CategoryType.income, defaultIncomeSources);
    await _seedAccountsIfEmpty();
  }

  Future<void> seedExpenseDefaultsIfEmpty() async {
    await _seedCategoriesIfEmpty(
      CategoryType.expense,
      defaultExpenseCategories,
    );
    await _seedAccountsIfEmpty();
  }

  Future<void> seedWalletDefaultsIfEmpty() async {
    await _seedAccountsIfEmpty();
  }

  Future<void> seedInvestmentDefaultsIfEmpty() async {
    await _seedCategoriesIfEmpty(
      CategoryType.investment,
      defaultInvestmentTypes,
    );
    await _seedAccountsIfEmpty();
  }

  Future<void> _seedCategoriesIfEmpty(
    CategoryType type,
    List<String> names,
  ) async {
    final existing = await categoryRepository.getAll(type: type);
    if (existing.isEmpty) {
      for (final name in names) {
        await categoryRepository.create(
          CategoryModel(name: name, type: type, isDefault: true),
        );
      }
    }
  }

  Future<void> _seedAccountsIfEmpty() async {
    final existingAccounts = await accountRepository.getAll(
      includeArchived: true,
    );
    if (existingAccounts.isEmpty) {
      await accountRepository.create(
        const AccountModel(name: 'Cash', type: AccountType.cash),
      );
      await accountRepository.create(
        const AccountModel(name: 'Bank Account', type: AccountType.bank),
      );
      await accountRepository.create(
        const AccountModel(name: 'UPI', type: AccountType.upi),
      );
    }
  }
}

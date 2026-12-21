import '../models/account_model.dart';
import '../models/category_model.dart';
import '../repositories/account_repository.dart';
import '../repositories/category_repository.dart';

/// Seeds default income categories and payment accounts idempotently.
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

  Future<void> seedIncomeDefaultsIfEmpty() async {
    final existingCategories = await categoryRepository.getAll(
      type: CategoryType.income,
    );
    if (existingCategories.isEmpty) {
      for (final name in defaultIncomeSources) {
        await categoryRepository.create(
          CategoryModel(name: name, type: CategoryType.income, isDefault: true),
        );
      }
    }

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

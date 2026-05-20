part of 'expense_provider.dart';

String _$expenseControllerHash() =>
    r'4de9ae0ac312933858623baaa08cf8aca1b433eb';

@ProviderFor(ExpenseController)
final expenseControllerProvider =
    AutoDisposeNotifierProvider<
      ExpenseController,
      ExpenseState
    >.internal(
      ExpenseController.new,
      name:
          r'expenseControllerProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment(
                'dart.vm.product',
              )
              ? null
              : _$expenseControllerHash,
      dependencies: null,
      allTransitiveDependencies:
          null,
    );

typedef _$ExpenseController =
    AutoDisposeNotifier<
      ExpenseState
    >;
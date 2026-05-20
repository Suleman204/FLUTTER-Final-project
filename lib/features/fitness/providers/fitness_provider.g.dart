part of 'fitness_provider.dart';

String _$fitnessControllerHash() =>
    r'fd7f8db9792769b00fd828107b88a4b9016d531f';

@ProviderFor(FitnessController)
final fitnessControllerProvider =
    AutoDisposeNotifierProvider<
      FitnessController,
      FitnessState
    >.internal(
      FitnessController.new,
      name: r'fitnessControllerProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment(
                'dart.vm.product',
              )
              ? null
              : _$fitnessControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$FitnessController =
    AutoDisposeNotifier<FitnessState>;
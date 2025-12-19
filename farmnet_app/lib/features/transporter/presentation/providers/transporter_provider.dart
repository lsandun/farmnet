import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/transporter_repository.dart';

// State Class
class TransporterState {
  final bool isLoading;
  final List<dynamic> availableJobs;
  final List<dynamic> myDeliveries;
  final String? error;

  TransporterState({
    this.isLoading = false,
    this.availableJobs = const [],
    this.myDeliveries = const [],
    this.error,
  });

  TransporterState copyWith({
    bool? isLoading,
    List<dynamic>? availableJobs,
    List<dynamic>? myDeliveries,
    String? error,
  }) {
    return TransporterState(
      isLoading: isLoading ?? this.isLoading,
      availableJobs: availableJobs ?? this.availableJobs,
      myDeliveries: myDeliveries ?? this.myDeliveries,
      error: error ?? this.error,
    );
  }
}

// Notifier
class TransporterNotifier extends StateNotifier<TransporterState> {
  final TransporterRepository _repository;

  TransporterNotifier(this._repository) : super(TransporterState());

  Future<void> loadAvailableJobs() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final jobs = await _repository.getAvailableJobs();
      state = state.copyWith(isLoading: false, availableJobs: jobs);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMyDeliveries() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final deliveries = await _repository.getMyDeliveries();
      state = state.copyWith(isLoading: false, myDeliveries: deliveries);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateJobStatus(int orderId, String status) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.updateJobStatus(orderId, status);
      // Refresh both lists
      await loadAvailableJobs();
      await loadMyDeliveries();
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

// Provider
final transporterProvider = StateNotifierProvider<TransporterNotifier, TransporterState>((ref) {
  final repository = ref.watch(transporterRepositoryProvider);
  return TransporterNotifier(repository);
});

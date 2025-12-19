import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/transporter_repository.dart';

// State Class
class TransporterState {
  final bool isLoading;
  final List<dynamic> availableJobs;
  final List<dynamic> myDeliveries;
  final String? error;
  final double totalEarnings;
  final int completedJobs;

  TransporterState({
    this.isLoading = false,
    this.availableJobs = const [],
    this.myDeliveries = const [],
    this.error,
    this.totalEarnings = 0.0,
    this.completedJobs = 0,
  });

  TransporterState copyWith({
    bool? isLoading,
    List<dynamic>? availableJobs,
    List<dynamic>? myDeliveries,
    String? error,
    double? totalEarnings,
    int? completedJobs,
  }) {
    return TransporterState(
      isLoading: isLoading ?? this.isLoading,
      availableJobs: availableJobs ?? this.availableJobs,
      myDeliveries: myDeliveries ?? this.myDeliveries,
      error: error ?? this.error,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      completedJobs: completedJobs ?? this.completedJobs,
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

  Future<void> loadStats() async {
    // Don't set global loading as this might be called quietly
    try {
      final stats = await _repository.getTransporterStats();
      state = state.copyWith(
        totalEarnings: (stats['total_earnings'] as num).toDouble(),
        completedJobs: stats['completed_jobs'] as int,
      );
    } catch (e) {
      print('Failed to load stats: $e');
    }
  }

  Future<void> updateJobStatus(int orderId, String status) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.updateJobStatus(orderId, status);
      // Refresh all data
      await loadAvailableJobs();
      await loadMyDeliveries();
      await loadStats(); // Refresh earnings if delivered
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../models/booking_model.dart';
import '../models/service_model.dart';
import '../repositories/professional_repository.dart';
import '../repositories/booking_repository.dart';
import '../services/auth_service.dart';

// Repositories Providers
final professionalRepositoryProvider = Provider(
  (ref) => ProfessionalRepository(),
);
final bookingRepositoryProvider = Provider((ref) => BookingRepository());

// Authentication Provider (using existing AuthService)
final authServiceProvider = Provider((ref) => AuthService());

// Current User State Provider
final currentUserProvider = FutureProvider<AppUser?>((ref) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.getCurrentAppUser();
});

// Professionals Providers
final allProfessionalsProvider = StreamProvider<List<AppUser>>((ref) {
  final repo = ref.watch(professionalRepositoryProvider);
  return repo.getProfessionals();
});

final professionalsByCategoryProvider =
    StreamProvider.family<List<AppUser>, ServiceType>((ref, category) {
      final repo = ref.watch(professionalRepositoryProvider);
      return repo.getProfessionalsByCategory(category);
    });

// Bookings Providers
final customerBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final repo = ref.watch(bookingRepositoryProvider);
  final user = ref.watch(currentUserProvider).value;

  if (user == null) return const Stream.empty();

  return repo.getCustomerBookings(user.uid);
});

final providerBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final repo = ref.watch(bookingRepositoryProvider);
  final user = ref.watch(currentUserProvider).value;

  if (user == null) return const Stream.empty();

  return repo.getProviderBookings(user.uid);
});
final topRatedProfessionalsProvider = StreamProvider<List<AppUser>>((ref) {
  final repo = ref.watch(professionalRepositoryProvider);
  return repo.getTopRatedProfessionals();
});

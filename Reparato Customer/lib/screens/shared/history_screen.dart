import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../models/service_model.dart';
import '../../providers/data_providers.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'Mis Servicios',
            style: GoogleFonts.inter(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: Colors.grey),
              onPressed: () async {
                final bookings = ref.read(customerBookingsProvider).value;
                if (bookings == null) return;

                final now = DateTime.now();
                final expired = bookings.where(
                  (b) =>
                      (b.status == BookingStatus.pending ||
                          b.status == BookingStatus.accepted) &&
                      b.scheduledDate.isBefore(
                        DateTime(now.year, now.month, now.day),
                      ),
                );

                if (expired.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No hay pedidos antiguos para limpiar'),
                    ),
                  );
                  return;
                }

                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Limpiar Pedidos'),
                    content: Text(
                      '¿Deseas eliminar definitivamente ${expired.length} pedidos cuya fecha ya pasó?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          'Eliminar',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  final repo = ref.read(bookingRepositoryProvider);
                  for (final b in expired) {
                    await repo.deleteBooking(b.id);
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Se eliminaron ${expired.length} pedidos',
                        ),
                      ),
                    );
                  }
                }
              },
            ),
            const SizedBox(width: 8),
          ],
          bottom: TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey,
            indicatorColor: AppColors.primary,
            labelStyle: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            unselectedLabelStyle: GoogleFonts.inter(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
            tabs: const [
              Tab(text: 'Próximos'),
              Tab(text: 'Historial'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _BookingsList(isUpcoming: true),
            _BookingsList(isUpcoming: false),
          ],
        ),
      ),
    );
  }
}

class _BookingsList extends ConsumerWidget {
  final bool isUpcoming;

  const _BookingsList({required this.isUpcoming});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(customerBookingsProvider);

    return bookingsAsync.when(
      data: (bookings) {
        final now = DateTime.now();
        final filteredBookings = bookings.where((b) {
          // Filter out expired pending/accepted bookings (more than 1 day old)
          final isExpired =
              isUpcoming &&
              (b.status == BookingStatus.pending ||
                  b.status == BookingStatus.accepted) &&
              b.scheduledDate.isBefore(DateTime(now.year, now.month, now.day));

          if (isExpired) return false;

          final isPendingOrAccepted =
              b.status == BookingStatus.pending ||
              b.status == BookingStatus.accepted ||
              b.status == BookingStatus.inProgress ||
              b.status == BookingStatus.waitingConfirmation;
          return isUpcoming ? isPendingOrAccepted : !isPendingOrAccepted;
        }).toList();

        if (filteredBookings.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_note, size: 64, color: Colors.grey[200]),
                const SizedBox(height: 16),
                Text(
                  isUpcoming
                      ? 'No tienes servicios próximos'
                      : 'No hay historial de servicios',
                  style: GoogleFonts.inter(color: Colors.grey[400]),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(24),
          itemCount: filteredBookings.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final booking = filteredBookings[index];
            return _ServiceCard(booking: booking);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _ServiceCard extends ConsumerWidget {
  final Booking booking;

  const _ServiceCard({required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isActionable =
        booking.status == BookingStatus.pending ||
        booking.status == BookingStatus.accepted ||
        booking.status == BookingStatus.inProgress;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[100]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getServiceIcon(booking.serviceType),
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.serviceName,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      booking.providerName ?? 'Buscando profesional...',
                      style: GoogleFonts.inter(
                        color: Colors.grey[500],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Color(booking.status.color).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  booking.status.displayName,
                  style: GoogleFonts.inter(
                    color: Color(booking.status.color),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: Colors.grey,
              ),
              const SizedBox(width: 4),
              Text(
                DateFormat('d MMMM yyyy', 'es').format(booking.scheduledDate),
                style: GoogleFonts.inter(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.access_time, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                booking.scheduledTime,
                style: GoogleFonts.inter(color: Colors.grey[600], fontSize: 13),
              ),
              const Spacer(),
              if (isActionable) ...[
                if (booking.status == BookingStatus.waitingConfirmation)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () async {
                        await ref
                            .read(bookingRepositoryProvider)
                            .updateBookingStatus(
                              booking.id,
                              BookingStatus.completed,
                            );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Confirmar',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                GestureDetector(
                  onTap: () => context.push('/chat', extra: booking),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Chat',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  IconData _getServiceIcon(ServiceType type) {
    switch (type) {
      case ServiceType.plumbing:
        return Icons.plumbing;
      case ServiceType.electrical:
        return Icons.electrical_services;
      case ServiceType.cleaning:
        return Icons.cleaning_services;
      case ServiceType.carpentry:
        return Icons.handyman;
      case ServiceType.painting:
        return Icons.format_paint;
      default:
        return Icons.build;
    }
  }
}

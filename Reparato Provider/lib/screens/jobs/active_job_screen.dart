import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/booking_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../providers/booking_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ActiveJobScreen extends ConsumerWidget {
  final Booking booking;
  const ActiveJobScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          AppStrings.jobExecution,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildJobSummaryCard(),
            const SizedBox(height: 32),
            _buildActionShortcuts(context),
            const SizedBox(height: 32),
            _buildEvidenceSection(),
            const SizedBox(height: 32),
            _buildNotesSection(),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () async {
                try {
                  await ref
                      .read(bookingRepositoryProvider)
                      .updateBookingStatus(
                        booking.id,
                        BookingStatus.waitingConfirmation,
                      );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Trabajo enviado para confirmación del cliente',
                        ),
                      ),
                    );
                    context.go('/dashboard');
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error al finalizar: $e')),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: AppColors.success,
              ),
              child: const Text('Completar Trabajo'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildJobSummaryCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Image.network(
            'https://media.istockphoto.com/id/1150247653/photo/handyman-plumber-repairing-sink-pipe.jpg?s=612x612&w=0&k=20&c=X78943_U_e_f_e_f_e_f=',
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'EN PROGRESO',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Text(
                      'ID: #${booking.id.substring(0, 5)}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  booking.serviceName,
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.person,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Cliente: ${booking.customerName}',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        booking.address,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionShortcuts(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionIcon(
          Icons.call,
          AppStrings.call,
          onTap: () async {
            if (booking.customerPhone != null) {
              final Uri launchUri = Uri(
                scheme: 'tel',
                path: booking.customerPhone,
              );
              await launchUrl(launchUri);
            }
          },
        ),
        _buildActionIcon(
          Icons.chat_bubble_rounded,
          AppStrings.message,
          onTap: () {
            context.push('/chat', extra: booking);
          },
        ),
        _buildActionIcon(
          Icons.navigation_rounded,
          AppStrings.navigate,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildActionIcon(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildEvidenceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.jobEvidence,
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildEvidenceCard(
                'Foto Antes',
                isLoaded: booking.beforePhotoUrl != null,
                imageUrl: booking.beforePhotoUrl,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildEvidenceCard('Foto Después', isLoaded: false),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEvidenceCard(
    String label, {
    required bool isLoaded,
    String? imageUrl,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF1F3F4)),
          ),
          child: isLoaded
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    imageUrl ??
                        'https://i.ytimg.com/vi/q1R-3T_ySDA/maxresdefault.jpg',
                    fit: BoxFit.cover,
                  ),
                )
              : const Center(
                  child: Icon(
                    Icons.add_a_photo_outlined,
                    color: AppColors.textSecondary,
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        if (isLoaded)
          Text(
            'Cargada 10:45 AM',
            style: GoogleFonts.inter(
              fontSize: 10,
              color: AppColors.success,
              fontWeight: FontWeight.bold,
            ),
          ),
        if (!isLoaded)
          Text(
            'Pendiente de carga',
            style: GoogleFonts.inter(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.internalNotes,
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          '“Se requiere cambiar la tubería de PVC de 1.5 pulgadas. El sello de silicona estaba desgastado.”',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontStyle: FontStyle.italic,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

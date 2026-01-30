import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../theme/app_colors.dart';
import '../../providers/data_providers.dart';
import '../../models/service_model.dart';
import '../../models/booking_model.dart';

// import 'services/transport/vehicle_service_screen.dart';
import '../shared/profile_screen.dart';
import '../shared/chat_list_screen.dart';
import '../shared/history_screen.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _HomeTab(onSeeAll: () => setState(() => _currentIndex = 1)),
          const HistoryScreen(),
          const ChatListScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final VoidCallback onSeeAll;
  const _HomeTab({required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.primary,
            expandedHeight: 140,
            floating: false,
            pinned: true,
            elevation: 0,
            centerTitle: true,
            title: null, // Move logic to FlexibleSpaceBar for bottom alignment
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              titlePadding: const EdgeInsets.only(bottom: 16),
              title: LayoutBuilder(
                builder: (context, constraints) {
                  final settings = context
                      .dependOnInheritedWidgetOfExactType<
                        FlexibleSpaceBarSettings
                      >();
                  final isExpanded =
                      settings == null ||
                      settings.currentExtent > (settings.minExtent + 35);

                  return AnimatedCrossFade(
                    duration: const Duration(milliseconds: 200),
                    crossFadeState: isExpanded
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    firstChild: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/LogoColorAzul.png',
                          height: 28,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Reparato',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    secondChild: Padding(
                      padding: const EdgeInsets.only(
                        bottom: 4,
                      ), // Align centered logo in collapsed app bar
                      child: Image.asset(
                        'assets/images/LogoColorAzul.png',
                        height: 28,
                      ),
                    ),
                  );
                },
              ),
            ),
            leadingWidth: 160,
            leading: Consumer(
              builder: (context, ref, child) {
                final userAsync = ref.watch(currentUserProvider);
                return userAsync.when(
                  data: (user) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 24, top: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'ENTREGA EN',
                            style: GoogleFonts.inter(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.white.withOpacity(0.8),
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: Colors.white,
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  user?.address ?? 'Ubicación...',
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                );
              },
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 24, top: 8),
                child: Consumer(
                  builder: (context, ref, child) {
                    final user = ref.watch(currentUserProvider).value;
                    return Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.5),
                          width: 1.5,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        backgroundImage: user?.photoUrl != null
                            ? NetworkImage(user!.photoUrl!)
                            : null,
                        child: user?.photoUrl == null
                            ? const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surfaceBackground,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      const _SearchBar(),
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Service Categories',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: Text(
                              'View all',
                              style: GoogleFonts.inter(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const _CategoriesSection(),
                      const SizedBox(height: 30),
                      Text(
                        'Top Rated Professionals',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const _TopRatedSection(),
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Reservas Recientes',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          TextButton(
                            onPressed: onSeeAll,
                            child: const Text('See All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _RecentBookingsSection(),
                      // Add extra padding at bottom to avoid overlap with nav bar
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextField(
        decoration: InputDecoration(
          icon: const Icon(Icons.search, color: Colors.grey),
          hintText: 'Search for a service...',
          hintStyle: GoogleFonts.inter(color: Colors.grey, fontSize: 14),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

class _TopRatedSection extends ConsumerWidget {
  const _TopRatedSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topRatedAsync = ref.watch(topRatedProfessionalsProvider);

    return topRatedAsync.when(
      data: (professionals) {
        if (professionals.isEmpty) {
          return const SizedBox(
            height: 100,
            child: Center(child: Text('No professionals found yet')),
          );
        }

        return SizedBox(
          height: 195,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: professionals.length,
            itemBuilder: (context, index) {
              final pro = professionals[index];
              final profile = pro.providerProfile;
              // Use curated soft colors based on index
              final backgroundColors = [
                const Color(0xFFF0F7FF), // Soft Blue
                const Color(0xFFFFF5F5), // Soft Red
                const Color(0xFFF5F3FF), // Soft Purple
                const Color(0xFFF0FDF4), // Soft Green
              ];
              final bgColor = backgroundColors[index % backgroundColors.length];

              return GestureDetector(
                onTap: () => context.push('/professional-profile', extra: pro),
                child: Container(
                  width: 200,
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 12,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  profile?.rating.toStringAsFixed(1) ?? '0.0',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Center(
                          child: Hero(
                            tag: 'pro-avatar-${pro.uid}',
                            child: CircleAvatar(
                              radius: 30,
                              backgroundColor: Colors.white,
                              backgroundImage: pro.photoUrl != null
                                  ? NetworkImage(pro.photoUrl!)
                                  : null,
                              child: pro.photoUrl == null
                                  ? const Icon(
                                      Icons.person,
                                      color: AppColors.primary,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pro.displayName,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        profile?.services.isNotEmpty == true
                            ? profile!.services
                                  .map(
                                    (s) => s.replaceAll('_', ' ').toUpperCase(),
                                  )
                                  .join(', ')
                            : 'Professional',
                        style: GoogleFonts.inter(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            profile?.servicePrices.isNotEmpty == true
                                ? 'RD\$ ${profile!.servicePrices.values.first.toStringAsFixed(0)}/hr'
                                : 'Check rates',
                            style: GoogleFonts.inter(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => context.push(
                              '/professional-profile',
                              extra: pro,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              minimumSize: const Size(0, 30),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ).copyWith(elevation: WidgetStateProperty.all(0)),
                            child: const Text(
                              'View',
                              style: TextStyle(fontSize: 10),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, st) => Center(child: Text('Error: $e')),
    );
  }
}

class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection();

  @override
  Widget build(BuildContext context) {
    final categories = ServiceCategory.getAllServices().take(6).toList();
    final backgroundColors = [
      const Color(0xFFF0F7FF), // Cleaning
      const Color(0xFFFFF7ED), // Plumbing
      const Color(0xFFF5F3FF), // Electricity
      const Color(0xFFF0FDF4), // Gardening
      const Color(0xFFFFF1F2), // Painting
      const Color(0xFFF8FAFC), // AC Repair
    ];
    final iconColors = [
      const Color(0xFF3B82F6),
      const Color(0xFFF97316),
      const Color(0xFF8B5CF6),
      const Color(0xFF22C55E),
      const Color(0xFFF43F5E),
      const Color(0xFF64748B),
    ];

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          return GestureDetector(
            onTap: () => context.push('/professionals', extra: cat),
            child: Container(
              width: 85,
              margin: const EdgeInsets.only(right: 12),
              child: Column(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: backgroundColors[index % backgroundColors.length],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Icon(
                        _getIconForType(cat.type),
                        color: iconColors[index % iconColors.length],
                        size: 32,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cat.name,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

IconData _getIconForType(ServiceType type) {
  switch (type) {
    case ServiceType.plumbing:
      return Icons.plumbing_rounded;
    case ServiceType.electrical:
      return Icons.electrical_services_rounded;
    case ServiceType.moving:
      return Icons.local_shipping_rounded;
    case ServiceType.cleaning:
      return Icons.cleaning_services_rounded;
    case ServiceType.painting:
      return Icons.format_paint_rounded;
    case ServiceType.carpentry:
      return Icons.handyman_rounded;
    case ServiceType.acRepair:
      return Icons.ac_unit_rounded;
    case ServiceType.applianceRepair:
      return Icons.home_repair_service_rounded;
    case ServiceType.gardening:
      return Icons.yard_rounded;
  }
}

class _RecentBookingsSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(customerBookingsProvider);

    return bookingsAsync.when(
      data: (bookings) {
        final now = DateTime.now();
        // Filter out expired bookings
        final validBookings = bookings.where((b) {
          final isExpired =
              (b.status == BookingStatus.pending ||
                  b.status == BookingStatus.accepted) &&
              b.scheduledDate.isBefore(DateTime(now.year, now.month, now.day));
          return !isExpired;
        }).toList();

        if (validBookings.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                'No tienes reservas recientes',
                style: GoogleFonts.inter(color: Colors.grey),
              ),
            ),
          );
        }

        // Show only the 3 most recent
        final recentBookings = validBookings.take(3).toList();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: recentBookings.map((booking) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _BookingCard(
                  serviceName: booking.serviceName,
                  providerName: booking.providerName ?? 'Profesional',
                  date: DateFormat(
                    'd MMMM yyyy',
                    'es',
                  ).format(booking.scheduledDate),
                  time: booking.scheduledTime,
                  status: booking.status.displayName,
                  statusColor: _getStatusColor(booking.status),
                ),
              );
            }).toList(),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Error: $e')),
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return AppColors.warning;
      case BookingStatus.accepted:
        return AppColors.info;
      case BookingStatus.inProgress:
        return AppColors.primary;
      case BookingStatus.completed:
        return AppColors.success;
      case BookingStatus.cancelled:
      case BookingStatus.rejected:
        return AppColors.error;
      case BookingStatus.waitingConfirmation:
        return Colors.purple;
    }
  }
}

class _BookingCard extends StatelessWidget {
  final String serviceName;
  final String providerName;
  final String date;
  final String time;
  final String status;
  final Color statusColor;

  const _BookingCard({
    required this.serviceName,
    required this.providerName,
    required this.date,
    required this.time,
    required this.status,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.build, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    serviceName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    providerName,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$date • $time',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

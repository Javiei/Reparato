import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_strings.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          AppStrings.earningsAndStats,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildBalanceSummary(),
            const SizedBox(height: 32),
            _buildWeeklyChart(),
            const SizedBox(height: 32),
            _buildTransactionsHeader(),
            const SizedBox(height: 16),
            _buildTransactionList(),
            const SizedBox(height: 32),
            _buildWithdrawButton(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceSummary() {
    return Row(
      children: [
        Expanded(
          child: _buildBalanceCard(
            label: AppStrings.availableBalance,
            value: r'$1,250.00',
            isActionable: true,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildBalanceCard(
            label: AppStrings.totalWeek,
            value: r'$480.00',
            trend: '+12% vs. anterior',
            isActionable: false,
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceCard({
    required String label,
    required String value,
    String? trend,
    required bool isActionable,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          if (isActionable)
            Row(
              children: [
                const Icon(
                  Icons.assignment_turned_in_rounded,
                  size: 12,
                  color: AppColors.success,
                ),
                const SizedBox(width: 4),
                Text(
                  'Listo para retirar',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          if (trend != null)
            Row(
              children: [
                const Icon(
                  Icons.trending_up,
                  size: 12,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  trend,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ganancias Semanales',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    r'$480.00',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Semana actual: 14 - 20 Oct',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'ESTA SEMANA',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = [
                          'LUN',
                          'MAR',
                          'MIÉ',
                          'JUE',
                          'VIE',
                          'SÁ',
                          'DOM',
                        ];
                        if (value % 1 != 0) return const SizedBox();
                        return Text(
                          days[value.toInt() % 7],
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: AppColors.textLight,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 30),
                      FlSpot(1, 45),
                      FlSpot(2, 40),
                      FlSpot(3, 80),
                      FlSpot(4, 50),
                      FlSpot(5, 70),
                      FlSpot(6, 65),
                    ],
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 4,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.2),
                          AppColors.primary.withValues(alpha: 0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          AppStrings.recentTransactions,
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        TextButton(
          onPressed: () {},
          child: const Text(
            'Ver todo',
            style: TextStyle(color: AppColors.success),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionList() {
    final transactions = [
      {
        'user': 'Juan Pérez',
        'date': '14 Oct, 2:30 PM',
        'type': 'Limpieza',
        'amount': r'+$45.00',
        'isCredit': true,
      },
      {
        'user': 'María García',
        'date': '13 Oct, 11:15 AM',
        'type': 'Plomería',
        'amount': r'+$120.00',
        'isCredit': true,
      },
      {
        'user': 'Carlos Rodríguez',
        'date': '12 Oct, 4:45 PM',
        'type': 'Jardinería',
        'amount': r'+$65.00',
        'isCredit': true,
      },
      {
        'user': 'Retiro a Cuenta...',
        'date': '11 Oct, 9:20 AM',
        'type': 'Transferencia',
        'amount': r'-$500.00',
        'isCredit': false,
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final tx = transactions[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: AppColors.background,
            child: tx['isCredit'] as bool
                ? const Icon(Icons.person, color: AppColors.textPrimary)
                : const Icon(
                    Icons.account_balance_rounded,
                    color: AppColors.textLight,
                  ),
          ),
          title: Text(
            tx['user'] as String,
            style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          subtitle: Text(
            '${tx['date']} • ${tx['type']}',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          trailing: Text(
            tx['amount'] as String,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: tx['isCredit'] as bool
                  ? AppColors.success
                  : AppColors.error,
            ),
          ),
        );
      },
    );
  }

  Widget _buildWithdrawButton() {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.account_balance_wallet_rounded, size: 20),
          const SizedBox(width: 8),
          Text(AppStrings.withdrawFunds),
        ],
      ),
    );
  }
}

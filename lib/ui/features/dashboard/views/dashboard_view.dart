import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:borrowback/data/repositories/loan_repository.dart';
import 'package:borrowback/domain/models/app_user.dart';
import 'package:borrowback/domain/models/loan.dart';
import 'package:borrowback/ui/core/app_theme.dart';
import 'package:borrowback/ui/core/loan_card.dart';
import '../../ai_chat/views/ai_chat_view.dart';
import '../../history/views/history_view.dart';
import '../../items/views/add_item_view.dart';
import '../../loan_detail/views/loan_detail_view.dart';
import '../../profile/views/profile_view.dart';
import '../../qr_handover/views/qr_handover_view.dart';
import '../../reminders/views/reminders_view.dart';
import '../view_models/dashboard_view_model.dart';

/// Page 1: Main Dashboard displaying Lent, Borrowed, Overdue, and Returned items.
class DashboardView extends StatelessWidget {
  const DashboardView({super.key, required this.currentUser});

  final AppUser currentUser;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => DashboardViewModel(
        loanRepository: ctx.read<LoanRepository>(),
        userId: currentUser.uid,
      ),
      child: _DashboardBody(currentUser: currentUser),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.currentUser});

  final AppUser currentUser;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.swap_horiz_rounded,
                  color: AppTheme.primaryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('BorrowBack'),
                  Text(
                    'Hi, ${currentUser.name.split(' ').first}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Loan History',
              icon: const Icon(Icons.history_rounded),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => HistoryView(
                    returnedLoans: vm.returnedLoans,
                    currentUser: currentUser,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Profile',
              icon: const Icon(Icons.person_outline_rounded),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProfileView(
                    user: currentUser,
                    lentCount: vm.lentLoans.length,
                    borrowedCount: vm.borrowedLoans.length,
                    returnedCount: vm.returnedLoans.length,
                  ),
                ),
              ),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppTheme.primaryColor,
            labelColor: AppTheme.primaryColor,
            unselectedLabelColor: Colors.grey.shade600,
            labelStyle: const TextStyle(fontWeight: FontWeight.w600),
            tabs: const [
              Tab(text: 'Lent'),
              Tab(text: 'Borrowed'),
              Tab(text: 'Overdue'),
              Tab(text: 'Returned'),
            ],
          ),
        ),
        body: vm.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: Column(
                    children: [
                      _SummaryStrip(vm: vm),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _LoanList(
                              loans: vm.lentLoans,
                              currentUser: currentUser,
                              emptyMessage: 'No active items lent out.',
                            ),
                            _LoanList(
                              loans: vm.borrowedLoans,
                              currentUser: currentUser,
                              emptyMessage: 'No items currently borrowed.',
                            ),
                            _LoanList(
                              loans: vm.overdueLoans,
                              currentUser: currentUser,
                              emptyMessage: 'Great! No overdue items.',
                            ),
                            _LoanList(
                              loans: vm.returnedLoans,
                              currentUser: currentUser,
                              emptyMessage: 'No completed loans yet.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddItemView(currentUser: currentUser),
            ),
          ),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Lend Item'),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: 0,
          backgroundColor: Colors.white,
          elevation: 2,
          onDestinationSelected: (idx) {
            if (idx == 1) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => QrScanView(currentUser: currentUser),
                ),
              );
            } else if (idx == 2) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RemindersView(
                    loans: vm.upcomingReminders,
                    currentUser: currentUser,
                  ),
                ),
              );
            } else if (idx == 3) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AiChatView(
                    loans: [
                      ...vm.lentLoans,
                      ...vm.borrowedLoans,
                      ...vm.returnedLoans,
                    ],
                  ),
                ),
              );
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.qr_code_scanner_rounded),
              label: 'Scan QR',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_outlined),
              label: 'Reminders',
            ),
            NavigationDestination(
              icon: Icon(Icons.smart_toy_outlined),
              label: 'AI Chat',
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({required this.vm});

  final DashboardViewModel vm;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 540;
        final cards = [
          _StatTile('Lent', vm.lentLoans.length, AppTheme.primaryColor,
              Icons.arrow_upward_rounded),
          _StatTile('Borrowed', vm.borrowedLoans.length,
              AppTheme.secondaryColor, Icons.arrow_downward_rounded),
          _StatTile('Overdue', vm.overdueLoans.length, AppTheme.overdueColor,
              Icons.warning_amber_rounded),
          _StatTile('Returned', vm.returnedLoans.length, AppTheme.successColor,
              Icons.check_circle_outline_rounded),
        ];
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: isWide
              ? Row(
                  children: cards
                      .map((c) => Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: c,
                            ),
                          ))
                      .toList(),
                )
              : GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.3,
                  children: cards,
                ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.label, this.count, this.color, this.icon);

  final String label;
  final int count;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoanList extends StatelessWidget {
  const _LoanList({
    required this.loans,
    required this.currentUser,
    required this.emptyMessage,
  });

  final List<Loan> loans;
  final AppUser currentUser;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (loans.isEmpty) {
      return Center(
        child: Text(
          emptyMessage,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: loans.length,
      itemBuilder: (context, index) {
        final loan = loans[index];
        return LoanCard(
          loan: loan,
          currentUserId: currentUser.uid,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LoanDetailView(
                loan: loan,
                currentUser: currentUser,
              ),
            ),
          ),
        );
      },
    );
  }
}

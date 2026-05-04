import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/customer_controller.dart';
import '../../controllers/connectivity_controller.dart';
import '../../core/routes/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_localizations.dart';
import '../widgets/customer_card.dart';
import '../widgets/balance_card.dart';
import '../widgets/quick_entry_bar.dart'; // used by _CustomersTab
import '../reports/reports_screen.dart';
import '../reminders/reminders_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final shopId = context.read<AuthController>().shopId;
      if (shopId != null) {
        context.read<CustomerController>().loadCustomers(shopId);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthController>();
    final custCtrl = context.watch<CustomerController>();
    final isOnline = context.watch<ConnectivityController>().isOnline;

    final tabs = [
      _DashboardTab(
        searchController: _searchController,
        auth: auth,
        custCtrl: custCtrl,
        isOnline: isOnline,
        l10n: l10n,
        onViewAll: () => setState(() => _currentIndex = 1),
      ),
      _CustomersTab(
        searchController: _searchController,
        auth: auth,
        custCtrl: custCtrl,
        isOnline: isOnline,
        l10n: l10n,
      ),
      const ReportsScreen(),
      const RemindersScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: tabs,
      ),
      floatingActionButton: _currentIndex <= 1
          ? FloatingActionButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRouter.addCustomer).then((_) {
                if (auth.shopId != null) {
                  custCtrl.loadCustomers(auth.shopId!);
                }
              }),
              backgroundColor: AppColors.primary,
              elevation: 6,
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 30,
              ),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textHint,
        backgroundColor: Colors.white,
        elevation: 8,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home_rounded),
            label: l10n.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.people_outline),
            activeIcon: const Icon(Icons.people),
            label: l10n.customers,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bar_chart_outlined),
            activeIcon: const Icon(Icons.bar_chart),
            label: l10n.reports,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.notifications_outlined),
            activeIcon: const Icon(Icons.notifications),
            label: l10n.reminders,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            activeIcon: const Icon(Icons.settings),
            label: l10n.settings,
          ),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final TextEditingController searchController;
  final AuthController auth;
  final CustomerController custCtrl;
  final bool isOnline;
  final AppLocalizations l10n;
  final VoidCallback onViewAll;

  const _DashboardTab({
    required this.searchController,
    required this.auth,
    required this.custCtrl,
    required this.isOnline,
    required this.l10n,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final previewCustomers = custCtrl.customers.take(5).toList();
    final youGetCount = custCtrl.customers.where((c) => c.balance > 0).length;
    final youPayCount = custCtrl.customers.where((c) => c.balance < 0).length;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () async {
          if (auth.shopId != null) {
            await custCtrl.loadCustomers(auth.shopId!);
          }
        },
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  children: [
                    _buildHeaderCard(),
                    const SizedBox(height: 16),
                    BalanceCard(
                      youGet: custCtrl.totalYouGet,
                      youPay: custCtrl.totalYouPay,
                      youGetCount: youGetCount,
                      youPayCount: youPayCount,
                      l10n: l10n,
                    ),
                    const SizedBox(height: 14),
                    QuickEntryBar(
                      shopId: auth.shopId,
                      l10n: l10n,
                    ),
                    const SizedBox(height: 14),
                    _buildSearchCard(),
                    const SizedBox(height: 16),
                    _buildSectionHeader(),
                  ],
                ),
              ),
            ),
            _buildCustomerPreviewList(context, previewCustomers),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    final shopTitle = auth.shopName.isEmpty ? l10n.appName : auth.shopName;
    final ownerText = l10n.isUrdu
        ? 'مالک: ${auth.ownerName.isEmpty ? l10n.appName : auth.ownerName}'
        : 'Owner: ${auth.ownerName.isEmpty ? l10n.appName : auth.ownerName}';
    final onlineText = isOnline
        ? (l10n.isUrdu ? 'آن لائن' : 'Online')
        : (l10n.isUrdu ? 'آف لائن' : 'Offline');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 18,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Text(
                'ک',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shopTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ownerText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isOnline ? AppColors.success : AppColors.textHint,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      onlineText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isOnline
                            ? AppColors.success
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.surfaceLight,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                auth.ownerName.isNotEmpty
                    ? auth.ownerName[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        onChanged: custCtrl.search,
        decoration: InputDecoration(
          hintText: 'Search by name or phone / نام یا فون',
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textHint),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textHint),
                  onPressed: () {
                    searchController.clear();
                    custCtrl.search('');
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    final viewAllText = l10n.isUrdu ? 'سب دیکھیں' : 'View All';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.people_alt_outlined,
                size: 16,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${l10n.customers} (${custCtrl.customers.length})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: onViewAll,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Row(
            children: [
              Text(viewAllText),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_ios_rounded, size: 12),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerPreviewList(BuildContext context, List previewCustomers) {
    if (custCtrl.isLoading) {
      return const SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (custCtrl.customers.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
          child: _buildEmptyStateCard(),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (ctx, i) {
            final customer = previewCustomers[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CustomerCard(
                customer: customer,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRouter.customerDetail,
                  arguments: {'customerId': customer.id},
                ).then((_) {
                  if (auth.shopId != null) {
                    custCtrl.loadCustomers(auth.shopId!);
                  }
                }),
                onAddUdhaar: () => Navigator.pushNamed(
                  context,
                  AppRouter.addTransaction,
                  arguments: {'customerId': customer.id, 'type': 'udhaar'},
                ).then((_) {
                  if (auth.shopId != null) {
                    custCtrl.loadCustomers(auth.shopId!);
                  }
                }),
                onAddPayment: () => Navigator.pushNamed(
                  context,
                  AppRouter.addTransaction,
                  arguments: {'customerId': customer.id, 'type': 'payment'},
                ).then((_) {
                  if (auth.shopId != null) {
                    custCtrl.loadCustomers(auth.shopId!);
                  }
                }),
              ),
            );
          },
          childCount: previewCustomers.length,
        ),
      ),
    );
  }

  Widget _buildEmptyStateCard() {
    final helperText = l10n.isUrdu
        ? 'پہلا گاہک شامل کرنے کے لئے + دبائیں'
        : 'Tap + to add your first customer';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.people_outline_rounded,
              size: 56, color: AppColors.textHint),
          const SizedBox(height: 12),
          Text(
            l10n.noCustomers,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            helperText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomersTab extends StatelessWidget {
  final TextEditingController searchController;
  final AuthController auth;
  final CustomerController custCtrl;
  final bool isOnline;
  final AppLocalizations l10n;

  const _CustomersTab({
    required this.searchController,
    required this.auth,
    required this.custCtrl,
    required this.isOnline,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: _buildTopBar(context),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                if (auth.shopId != null) {
                  await custCtrl.loadCustomers(auth.shopId!);
                }
              },
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Column(
                        children: [
                          _buildSearchCard(),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _filterChip(
                                  label: l10n.all,
                                  urduLabel: 'سب',
                                  value: 'all',
                                  count: custCtrl.totalCustomerCount,
                                ),
                              ),
                              Expanded(
                                child: _filterChip(
                                  label: l10n.oweMe,
                                  urduLabel: 'ملنا ہے',
                                  value: 'owe_me',
                                  count: custCtrl.oweMeCount,
                                ),
                              ),
                              Expanded(
                                child: _filterChip(
                                  label: l10n.iOwe,
                                  urduLabel: 'دینا ہے',
                                  value: 'i_owe',
                                  count: custCtrl.iOweCount,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildCustomerList(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.customers,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'گاہک',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () =>
              Navigator.pushNamed(context, AppRouter.addCustomer).then((_) {
            if (auth.shopId != null) {
              custCtrl.loadCustomers(auth.shopId!);
            }
          }),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.person_add_alt_1_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'شامل کریں',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        onChanged: custCtrl.search,
        decoration: InputDecoration(
          hintText: 'Search by name or phone / نام یا فون',
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textHint),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textHint),
                  onPressed: () {
                    searchController.clear();
                    custCtrl.search('');
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required String urduLabel,
    required String value,
    required int count,
  }) {
    final isSelected = custCtrl.filter == value;
    return GestureDetector(
      onTap: () => custCtrl.setFilter(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.only(top: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryLight
                        : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              urduLabel,
              style: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.textHint,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 3,
              width: 58,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerList(BuildContext context) {
    if (custCtrl.isLoading) {
      return const SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }
    if (custCtrl.customers.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Icon(Icons.people_outline_rounded,
                    size: 56, color: AppColors.textHint),
                const SizedBox(height: 12),
                Text(
                  l10n.noCustomers,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tap + to add your first customer / + دبا کر پہلا گاہک شامل کریں',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (ctx, i) {
            final customer = custCtrl.customers[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CustomerCard(
                customer: customer,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRouter.customerDetail,
                  arguments: {'customerId': customer.id},
                ).then((_) {
                  if (auth.shopId != null) {
                    custCtrl.loadCustomers(auth.shopId!);
                  }
                }),
                onAddUdhaar: () => Navigator.pushNamed(
                  context,
                  AppRouter.addTransaction,
                  arguments: {'customerId': customer.id, 'type': 'udhaar'},
                ).then((_) {
                  if (auth.shopId != null) {
                    custCtrl.loadCustomers(auth.shopId!);
                  }
                }),
                onAddPayment: () => Navigator.pushNamed(
                  context,
                  AppRouter.addTransaction,
                  arguments: {'customerId': customer.id, 'type': 'payment'},
                ).then((_) {
                  if (auth.shopId != null) {
                    custCtrl.loadCustomers(auth.shopId!);
                  }
                }),
              ),
            );
          },
          childCount: custCtrl.customers.length,
        ),
      ),
    );
  }
}

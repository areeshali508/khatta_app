import 'package:flutter/material.dart';
import '../../views/splash/splash_screen.dart';
import '../../views/auth/login_screen.dart';
import '../../views/auth/create_shop_screen.dart';
import '../../views/home/home_screen.dart';
import '../../views/customers/customer_detail_screen.dart';
import '../../views/customers/add_customer_screen.dart';
import '../../views/transactions/add_transaction_screen.dart';
import '../../views/transactions/receipt_screen.dart';
import '../../views/reports/reports_screen.dart';
import '../../views/reminders/reminders_screen.dart';
import '../../views/settings/settings_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String createShop = '/create-shop';
  static const String home = '/home';
  static const String customerList = '/customers';
  static const String customerDetail = '/customer-detail';
  static const String addCustomer = '/add-customer';
  static const String addTransaction = '/add-transaction';
  static const String receipt = '/receipt';
  static const String reports = '/reports';
  static const String reminders = '/reminders';
  static const String settings = '/settings';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _route(const SplashScreen());
      case login:
        return _route(const LoginScreen());
      case createShop:
        return _route(const CreateShopScreen());
      case home:
        return _route(const HomeScreen());
      case customerList:
        return _route(const HomeScreen());
      case customerDetail:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return _route(CustomerDetailScreen(customerId: args['customerId']));
      case addCustomer:
        return _route(const AddCustomerScreen());
      case addTransaction:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return _route(AddTransactionScreen(
          customerId: args['customerId'] ?? 0,
          type: args['type'] ?? 'udhaar',
          initialAmount: args['amount'] != null ? (args['amount'] as num).toDouble() : null,
        ));
      case receipt:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return _route(ReceiptScreen(
          transaction: Map<String, dynamic>.from(args['transaction'] ?? args),
          customerName: args['customerName'] ?? '',
          customerPhone: args['customerPhone'] ?? '',
        ));
      case AppRouter.reports:
        return _route(const ReportsScreen());
      case reminders:
        return _route(const RemindersScreen());
      case AppRouter.settings:
        return _route(const SettingsScreen());
      default:
        return _route(const SplashScreen());
    }
  }

  static MaterialPageRoute _route(Widget page) {
    return MaterialPageRoute(builder: (_) => page);
  }
}

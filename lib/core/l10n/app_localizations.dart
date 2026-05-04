import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  bool get isUrdu => locale.languageCode == 'ur';

  static final Map<String, Map<String, String>> _localizedStrings = {
    'en': {
      'app_name': 'Khatta',
      'login': 'Login',
      'phone_number': 'Phone Number',
      'send_otp': 'Send OTP',
      'continue_as_guest': 'Continue as Guest',
      'enter_otp': 'Enter OTP',
      'verify': 'Verify',
      'shop_name': 'Shop Name',
      'owner_name': 'Owner Name',
      'continue': 'Continue',
      'home': 'Home',
      'customers': 'Customers',
      'you_get': 'You Get',
      'you_pay': 'You Pay',
      'add_customer': 'Add Customer',
      'search_customers': 'Search customers...',
      'all': 'All',
      'owe_me': 'Owe Me',
      'i_owe': 'I Owe',
      'add_udhaar': '+ Udhaar',
      'add_payment': '- Payment',
      'amount': 'Amount',
      'notes': 'Notes (Optional)',
      'product': 'Product',
      'quantity': 'Quantity',
      'save': 'Save',
      'udhaar': 'Udhaar',
      'payment': 'Payment',
      'receipt': 'Receipt',
      'share_whatsapp': 'Share on WhatsApp',
      'done': 'Done',
      'reports': 'Reports',
      'today': 'Today',
      'week': 'This Week',
      'month': 'This Month',
      'total_credit': 'Total Credit',
      'total_payment': 'Total Payment',
      'reminders': 'Reminders',
      'send_reminder': 'Send Reminder',
      'settings': 'Settings',
      'profile': 'Profile',
      'language': 'Language',
      'backup_restore': 'Backup & Restore',
      'notifications': 'Notifications',
      'logout': 'Logout',
      'no_customers': 'No customers yet',
      'no_transactions': 'No transactions yet',
      'delete': 'Delete',
      'edit': 'Edit',
      'cancel': 'Cancel',
      'confirm': 'Confirm',
      'success': 'Success',
      'error': 'Error',
      'quick_entry': 'Quick Entry',
      'enter_amount': 'Enter Amount',
      'name': 'Name',
      'phone': 'Phone',
      'address': 'Address',
      'balance': 'Balance',
      'last_transaction': 'Last Transaction',
      'transaction_history': 'Transaction History',
      'net_balance': 'Net Balance',
      'saved': 'Saved!',
      'create_shop': 'Create Shop',
      'pending_reminders': 'Pending Reminders',
      'dark_mode': 'Dark Mode',
      'currency': 'Rs',
    },
    'ur': {
      'app_name': 'کھاتہ',
      'login': 'لاگ ان',
      'phone_number': 'فون نمبر',
      'send_otp': 'OTP بھیجیں',
      'continue_as_guest': 'مہمان کے طور پر جاری رکھیں',
      'enter_otp': 'OTP درج کریں',
      'verify': 'تصدیق کریں',
      'shop_name': 'دکان کا نام',
      'owner_name': 'مالک کا نام',
      'continue': 'جاری رکھیں',
      'home': 'ہوم',
      'customers': 'گاہک',
      'you_get': 'آپ کو ملنا ہے',
      'you_pay': 'آپ کو دینا ہے',
      'add_customer': 'گاہک شامل کریں',
      'search_customers': 'گاہک تلاش کریں...',
      'all': 'سب',
      'owe_me': 'مجھے ملنا ہے',
      'i_owe': 'مجھے دینا ہے',
      'add_udhaar': '+ ادھار',
      'add_payment': '- ادائیگی',
      'amount': 'رقم',
      'notes': 'نوٹس (اختیاری)',
      'product': 'پروڈکٹ',
      'quantity': 'مقدار',
      'save': 'محفوظ کریں',
      'udhaar': 'ادھار',
      'payment': 'ادائیگی',
      'receipt': 'رسید',
      'share_whatsapp': 'واٹس ایپ پر شیئر کریں',
      'done': 'مکمل',
      'reports': 'رپورٹ',
      'today': 'آج',
      'week': 'اس ہفتے',
      'month': 'اس مہینے',
      'total_credit': 'کل ادھار',
      'total_payment': 'کل ادائیگی',
      'reminders': 'یاد دہانی',
      'send_reminder': 'یاد دہانی بھیجیں',
      'settings': 'ترتیبات',
      'profile': 'پروفائل',
      'language': 'زبان',
      'backup_restore': 'بیک اپ اور بحالی',
      'notifications': 'اطلاعات',
      'logout': 'لاگ آؤٹ',
      'no_customers': 'ابھی تک کوئی گاہک نہیں',
      'no_transactions': 'ابھی تک کوئی لین دین نہیں',
      'delete': 'حذف کریں',
      'edit': 'ترمیم کریں',
      'cancel': 'منسوخ کریں',
      'confirm': 'تصدیق کریں',
      'success': 'کامیاب',
      'error': 'خطا',
      'quick_entry': 'فوری اندراج',
      'enter_amount': 'رقم درج کریں',
      'name': 'نام',
      'phone': 'فون',
      'address': 'پتہ',
      'balance': 'بیلنس',
      'last_transaction': 'آخری لین دین',
      'transaction_history': 'لین دین کی تاریخ',
      'net_balance': 'خالص بیلنس',
      'saved': 'محفوظ ہو گیا!',
      'create_shop': 'دکان بنائیں',
      'pending_reminders': 'زیر التواء یاد دہانیاں',
      'dark_mode': 'ڈارک موڈ',
      'currency': 'Rs',
    },
  };

  String translate(String key) {
    final lang = locale.languageCode;
    return _localizedStrings[lang]?[key] ??
        _localizedStrings['en']?[key] ??
        key;
  }

  String get appName => translate('app_name');
  String get login => translate('login');
  String get phoneNumber => translate('phone_number');
  String get sendOtp => translate('send_otp');
  String get continueAsGuest => translate('continue_as_guest');
  String get enterOtp => translate('enter_otp');
  String get verify => translate('verify');
  String get shopName => translate('shop_name');
  String get ownerName => translate('owner_name');
  String get cont => translate('continue');
  String get home => translate('home');
  String get customers => translate('customers');
  String get youGet => translate('you_get');
  String get youPay => translate('you_pay');
  String get addCustomer => translate('add_customer');
  String get searchCustomers => translate('search_customers');
  String get all => translate('all');
  String get oweMe => translate('owe_me');
  String get iOwe => translate('i_owe');
  String get addUdhaar => translate('add_udhaar');
  String get addPayment => translate('add_payment');
  String get amount => translate('amount');
  String get notes => translate('notes');
  String get product => translate('product');
  String get quantity => translate('quantity');
  String get save => translate('save');
  String get udhaar => translate('udhaar');
  String get payment => translate('payment');
  String get receipt => translate('receipt');
  String get shareWhatsapp => translate('share_whatsapp');
  String get done => translate('done');
  String get reports => translate('reports');
  String get today => translate('today');
  String get week => translate('week');
  String get month => translate('month');
  String get totalCredit => translate('total_credit');
  String get totalPayment => translate('total_payment');
  String get reminders => translate('reminders');
  String get sendReminder => translate('send_reminder');
  String get settings => translate('settings');
  String get profile => translate('profile');
  String get language => translate('language');
  String get backupRestore => translate('backup_restore');
  String get notifications => translate('notifications');
  String get logout => translate('logout');
  String get noCustomers => translate('no_customers');
  String get noTransactions => translate('no_transactions');
  String get delete => translate('delete');
  String get edit => translate('edit');
  String get cancel => translate('cancel');
  String get confirm => translate('confirm');
  String get success => translate('success');
  String get error => translate('error');
  String get quickEntry => translate('quick_entry');
  String get enterAmount => translate('enter_amount');
  String get name => translate('name');
  String get phone => translate('phone');
  String get address => translate('address');
  String get balance => translate('balance');
  String get lastTransaction => translate('last_transaction');
  String get transactionHistory => translate('transaction_history');
  String get netBalance => translate('net_balance');
  String get saved => translate('saved');
  String get createShop => translate('create_shop');
  String get pendingReminders => translate('pending_reminders');
  String get darkMode => translate('dark_mode');
  String get currency => translate('currency');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'ur'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

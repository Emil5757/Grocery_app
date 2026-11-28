import '../../../../core/constants/app_texts.dart';

/// Copy for the Menu and its info pages (layout from the designs, text
/// written for eGrocery).
/// Swap these for API data once a backend exists.

/// What a Menu row does when tapped.
enum MenuAction {
  inviteFriend,
  aboutUs,
  faqs,
  terms,
  helpCenter,
  rateApp,
  privacyPolicy,
  contactUs,
  logout,
}

class MenuItemModel {
  const MenuItemModel({required this.label, required this.action});

  final String label;
  final MenuAction action;

  /// Rows above the gap.
  static const List<MenuItemModel> items = [
    MenuItemModel(label: AppTexts.inviteFriend, action: MenuAction.inviteFriend),
    MenuItemModel(label: AppTexts.aboutUs, action: MenuAction.aboutUs),
    MenuItemModel(label: AppTexts.faqs, action: MenuAction.faqs),
    MenuItemModel(label: AppTexts.termsAndConditions, action: MenuAction.terms),
    MenuItemModel(label: AppTexts.helpCenter, action: MenuAction.helpCenter),
    MenuItemModel(label: AppTexts.rateThisApp, action: MenuAction.rateApp),
    MenuItemModel(label: AppTexts.privacyPolicy, action: MenuAction.privacyPolicy),
    MenuItemModel(label: AppTexts.contactUs, action: MenuAction.contactUs),
  ];

  /// Sits apart at the bottom.
  static const MenuItemModel logout =
      MenuItemModel(label: AppTexts.logout, action: MenuAction.logout);
}

abstract final class AboutContent {
  static const List<String> paragraphs = [
    'eGrocery brings your daily needs to your door. Fresh vegetables, fish and '
        'meat, medicine, baby care, beauty, office and pet supplies: everything a '
        'household buys every week, in one app, at fair prices.',
    'We work directly with local farmers and trusted suppliers, check every '
        'order by hand and pack fresh food in cooled bags, so it reaches you the '
        'way it left the shelf. Most orders arrive the same day.',
    'Pay the way you like: card, PayPal or cash on delivery. If something is '
        'not right, tell us within 24 hours and we will replace it or give your '
        'money back. Thank you for shopping with us!',
  ];
}

class FaqModel {
  const FaqModel({required this.question, required this.answer});

  final String question;

  /// One string per paragraph.
  final List<String> answer;

  /// Space above the 2nd, 3rd ... answer paragraph, as drawn in the design
  /// (the last value repeats for longer answers).
  static const List<double> paragraphGaps = [15.6, 27];

  static const List<FaqModel> items = [
    FaqModel(
      question: 'How long does delivery take?',
      answer: [
        'Orders placed before 4 pm arrive the same day; later orders arrive the '
            'next morning. You can follow your courier live on the Order Tracking '
            'map.',
      ],
    ),
    FaqModel(
      question: 'What is the refund system?',
      answer: [
        'If an item is damaged, missing or not fresh, tell us within 24 hours of '
            'delivery from My Orders or Contact Us.',
        'We replace the item with your next order or refund it. Card and PayPal '
            'refunds go back to the same account within 3-5 working days; cash on '
            'delivery orders are refunded to your eGrocery wallet straight away.',
        'Opened medicine and personal care items cannot be returned unless they '
            'are faulty.',
      ],
    ),
    FaqModel(
      question: 'Is there a minimum order?',
      answer: [
        'No. Delivery is free on orders over \$20; below that a small delivery fee '
            'is shown at checkout before you pay.',
      ],
    ),
    FaqModel(
      question: 'Can I change or cancel my order?',
      answer: [
        'Yes, while it is still "Confirmed". Open My Orders, choose the order and '
            'tap Cancel, or call us and we will change it for you.',
      ],
    ),
  ];
}

class TermsSectionModel {
  const TermsSectionModel({required this.title, required this.body});

  final String title;
  final String body;

  /// Two lines, broken where the design breaks them.
  static const String heading = 'General app usage last revised\nNovember 2026.';

  static const String intro =
      'Welcome to eGrocery. By creating an account or placing an order you agree '
      'to these terms. Please read them carefully; they explain what you can '
      'expect from us and what we expect from you.';

  static const List<TermsSectionModel> sections = [
    TermsSectionModel(
      title: 'Agreement',
      body: 'These terms apply every time you use the app. We may update them; '
          'when we do, we change the revision date above and tell you in the app. '
          'Using eGrocery after a change means you accept the new terms.',
    ),
    TermsSectionModel(
      title: 'Account',
      body: 'You need an account to order. Keep your password private and use a '
          'phone number you own: we use it to confirm orders and deliveries. You '
          'are responsible for orders placed from your account.',
    ),
    TermsSectionModel(
      title: 'Orders, Prices and Payment',
      body: 'Prices include tax and are shown before you pay. An order is accepted '
          'when you receive the confirmation. If an item runs out we will contact '
          'you and refund it; you are never charged for items you do not receive.',
    ),
    TermsSectionModel(
      title: 'Relationship With Groceries',
      body: 'eGrocery sells products from local farms and brands. Product photos '
          'are examples; fresh food can differ slightly in size and colour. '
          'Medicine is sold under the advice printed on the pack; ask a doctor or '
          'pharmacist if you are not sure.',
    ),
  ];
}

abstract final class HelpContent {
  static const List<String> topQuestions = [
    'How do I return my items?',
    'How to use collection point?',
    'What is Grocery?',
    'How can i add new delivery address?',
    'How can i avail Sticker Price?',
  ];

  static const List<String> topics = [
    'My Account',
    'Payments & Wallet',
    'Shipping & Delivery',
    'Vouchers & Promotions',
    'Ordering',
  ];
}

abstract final class ContactContent {
  static const List<String> phones = ['+8801710000000', '+8801710000000'];
  static const String email = 'Jonarban45@gmail.com';
  static const String address = '26/C Mohammadpur\nDhaka, Bangladesh';
}

// Akun & pengaturan mock (hilang saat app ditutup); Tahap 4: Firebase.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/notification_settings.dart';
import '../models/privacy_settings.dart';

class Account {
  const Account({
    this.phone = '+6281200000000',
    this.name = '',
    this.about = '',
    this.locale = const Locale('id'),
    this.privacy = const PrivacySettings(),
    this.notifications = const NotificationSettings(),
    this.cacheMb = 24,
  });

  final String phone;
  final String name;
  final String about;
  final Locale locale;
  final PrivacySettings privacy;
  final NotificationSettings notifications;
  final int cacheMb;

  Account copyWith({
    String? phone,
    String? name,
    String? about,
    Locale? locale,
    PrivacySettings? privacy,
    NotificationSettings? notifications,
    int? cacheMb,
  }) => Account(
    phone: phone ?? this.phone,
    name: name ?? this.name,
    about: about ?? this.about,
    locale: locale ?? this.locale,
    privacy: privacy ?? this.privacy,
    notifications: notifications ?? this.notifications,
    cacheMb: cacheMb ?? this.cacheMb,
  );
}

class AccountNotifier extends Notifier<Account> {
  @override
  Account build() => const Account();

  void change(Account Function(Account) update) => state = update(state);
}

final accountProvider = NotifierProvider<AccountNotifier, Account>(
  AccountNotifier.new,
);

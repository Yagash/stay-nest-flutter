import 'package:flutter/material.dart';

/// Notification categories a customer can receive. Mirrors the events in the
/// notification service; [isTransactional] ones cannot be switched off.
enum NotificationCategory {
  listingUpdates(
    'New PGs & listing updates',
    'When new PGs are published in areas you browse',
    Icons.apartment_outlined,
  ),
  savedPgUpdates(
    'Saved PG updates',
    'Price or availability changes on PGs you saved',
    Icons.favorite_border,
  ),
  reminders(
    'Reminders',
    'Helpful reminders about your search',
    Icons.alarm_outlined,
  ),
  announcements(
    'PG announcements',
    'Messages from PGs you are interested in',
    Icons.campaign_outlined,
    isAvailable: false,
  ),
  accountSecurity(
    'Account & security',
    'Sign-ins from new devices and account changes',
    Icons.verified_user_outlined,
    isTransactional: true,
  );

  const NotificationCategory(
    this.label,
    this.description,
    this.icon, {
    this.isTransactional = false,
    this.isAvailable = true,
  });

  final String label;
  final String description;
  final IconData icon;

  /// Security/account messages are always delivered.
  final bool isTransactional;

  /// False for categories planned for a later release.
  final bool isAvailable;
}

/// Delivery channels. Only push exists in the first release.
enum NotificationChannel {
  push('Push notifications', Icons.notifications_active_outlined),
  sms('SMS', Icons.sms_outlined, isAvailable: false),
  whatsapp('WhatsApp', Icons.chat_outlined, isAvailable: false),
  email('Email', Icons.email_outlined, isAvailable: false);

  const NotificationChannel(this.label, this.icon, {this.isAvailable = true});
  final String label;
  final IconData icon;
  final bool isAvailable;
}

@immutable
class CustomerNotification {
  const CustomerNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.createdAt,
    this.readAt,
    this.pgId,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String body;
  final DateTime createdAt;

  /// Set when the app acknowledges the notification as read.
  final DateTime? readAt;

  /// Deep link target. Only an ID — never tokens or personal data.
  final String? pgId;

  bool get isRead => readAt != null;

  CustomerNotification markedRead(DateTime at) => CustomerNotification(
    id: id,
    category: category,
    title: title,
    body: body,
    createdAt: createdAt,
    readAt: readAt ?? at,
    pgId: pgId,
  );
}

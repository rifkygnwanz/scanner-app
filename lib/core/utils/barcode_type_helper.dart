import 'package:flutter/material.dart';
import 'package:scanner_mobile_app/core/constants/app_colors.dart';

abstract final class BarcodeTypeHelper {
  static String fromValue(String value) {
    final v = value.trim().toLowerCase();
    if (v.startsWith('http://') || v.startsWith('https://')) return 'url';
    if (v.startsWith('mailto:')) return 'email';
    if (v.startsWith('tel:')) return 'phone';
    if (v.startsWith('sms:') || v.startsWith('smsto:')) return 'sms';
    if (v.startsWith('wifi:')) return 'wifi';
    if (v.startsWith('begin:vcard') || v.startsWith('begin:vevent')) {
      return 'contact';
    }
    if (v.startsWith('geo:')) return 'location';
    if (RegExp(r'^\+?[\d\s\-\(\)\.]{7,15}$').hasMatch(value.trim())) {
      return 'phone';
    }
    return 'text';
  }

  static String displayLabel(String type) => switch (type) {
        'url' => 'URL',
        'email' => 'Email',
        'phone' => 'Phone',
        'sms' => 'SMS',
        'wifi' => 'Wi-Fi',
        'contact' => 'Contact',
        'location' => 'Location',
        _ => 'Text',
      };

  static Color chipColor(String type) => switch (type) {
        'url' => AppColors.chipUrl,
        'email' => AppColors.chipEmail,
        'phone' => AppColors.chipPhone,
        'sms' => AppColors.chipSms,
        'wifi' => AppColors.chipWifi,
        'contact' => AppColors.chipContact,
        'location' => AppColors.chipLocation,
        _ => AppColors.chipText,
      };

  static IconData chipIcon(String type) => switch (type) {
        'url' => Icons.link_rounded,
        'email' => Icons.email_outlined,
        'phone' => Icons.phone_outlined,
        'sms' => Icons.sms_outlined,
        'wifi' => Icons.wifi_rounded,
        'contact' => Icons.contact_page_outlined,
        'location' => Icons.location_on_outlined,
        _ => Icons.text_fields_rounded,
      };

  static String launchableUri(String value, String type) {
    if (type == 'email' && !value.startsWith('mailto:')) return 'mailto:$value';
    if (type == 'phone' && !value.startsWith('tel:')) return 'tel:$value';
    return value;
  }

  static bool isLaunchable(String type) =>
      ['url', 'email', 'phone', 'sms', 'location'].contains(type);
}

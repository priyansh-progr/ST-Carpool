import 'dart:collection';
import 'package:flutter/foundation.dart';

class CommutePreferenceModel {
  // --- IDENTITY ---
  final String userId;

  // --- LOCATION ---
  final String pickupAddress;
  final double pickupLat;
  final double pickupLng;
  final String homeAddress;
  final double homeLat;
  final double homeLng;
  final String officeAddress;
  final double officeLat;
  final double officeLng;

  // --- TIME ---
  // 1. Immutable collection protection with sorted order consistency injection
  final UnmodifiableListView<String> officeDays;
  final String morningStart;
  final String morningEnd;
  final String eveningStart;
  final String eveningEnd;

  // --- PREFERENCES ---
  final int walkingRadius;
  final int pickupRadius;

  // --- NOTIFICATIONS ---
  final bool notifyOnMatch;
  final bool remindBeforeCommute;
  final bool weeklyReminder;

  // --- RIDE DEFAULTS ---
  final int seats;
  final bool autoAccept;
  final bool recurringRide;
  final int allowedDelay;

  CommutePreferenceModel({
    required this.userId,
    required List<String> officeDays,
    required this.pickupAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.homeAddress,
    required this.homeLat,
    required this.homeLng,
    required this.officeAddress,
    required this.officeLat,
    required this.officeLng,
    required this.morningStart,
    required this.morningEnd,
    required this.eveningStart,
    required this.eveningEnd,
    required this.walkingRadius,
    required this.pickupRadius,
    required this.notifyOnMatch,
    required this.remindBeforeCommute,
    required this.weeklyReminder,
    required this.seats,
    required this.autoAccept,
    required this.recurringRide,
    required this.allowedDelay,
  }) : officeDays = UnmodifiableListView(
            [...officeDays]..sort()); // 1. Sorted constructor normalization

  factory CommutePreferenceModel.empty() {
    return CommutePreferenceModel(
      userId: '',
      officeDays: const [],
      pickupAddress: '',
      pickupLat: 0.0,
      pickupLng: 0.0,
      homeAddress: '',
      homeLat: 0.0,
      homeLng: 0.0,
      officeAddress: '',
      officeLat: 0.0,
      officeLng: 0.0,
      morningStart: '',
      morningEnd: '',
      eveningStart: '',
      eveningEnd: '',
      walkingRadius: 300,
      pickupRadius: 500,
      notifyOnMatch: true,
      remindBeforeCommute: true,
      weeklyReminder: true,
      seats: 4,
      autoAccept: false,
      recurringRide: true,
      allowedDelay: 5,
    );
  }

  // --- CORE SYSTEM HELPERS & ACCESSORS ---

  bool get hasCompletePreferences {
    return officeDays.isNotEmpty &&
        pickupAddress.isNotEmpty &&
        officeAddress.isNotEmpty &&
        morningStart.isNotEmpty &&
        eveningStart.isNotEmpty;
  }

  // ⭐ Bonus: State verification evaluation bindings
  bool get isMorningConfigured =>
      morningStart.isNotEmpty && morningEnd.isNotEmpty;

  bool get isEveningConfigured =>
      eveningStart.isNotEmpty && eveningEnd.isNotEmpty;

  // ⭐ Bonus: Cumulative composite confirmation wrapper
  bool get isFullyConfigured =>
      hasCompletePreferences && isMorningConfigured && isEveningConfigured;

  bool get isRecurringEnabled => recurringRide;

  bool get canAutoPublish => recurringRide && autoAccept;

  factory CommutePreferenceModel.fromJson(Map<String, dynamic> json) {
    return CommutePreferenceModel(
      userId: json['user_id'] ?? '',
      officeDays: List<String>.from(json['office_days'] ?? []),
      pickupAddress: json['pickup_address'] ?? '',
      pickupLat: (json['pickup_lat'] as num?)?.toDouble() ?? 0.0,
      pickupLng: (json['pickup_lng'] as num?)?.toDouble() ?? 0.0,
      homeAddress: json['home_address'] ?? '',
      homeLat: (json['home_lat'] as num?)?.toDouble() ?? 0.0,
      homeLng: (json['home_lng'] as num?)?.toDouble() ?? 0.0,
      officeAddress: json['office_address'] ?? '',
      officeLat: (json['office_lat'] as num?)?.toDouble() ?? 0.0,
      officeLng: (json['office_lng'] as num?)?.toDouble() ?? 0.0,
      morningStart: json['morning_start'] ?? '',
      morningEnd: json['morning_end'] ?? '',
      eveningStart: json['evening_start'] ?? '',
      eveningEnd: json['evening_end'] ?? '',
      walkingRadius: json['walking_radius'] ?? 300,
      pickupRadius: json['pickup_radius'] ?? 500,
      notifyOnMatch: json['notify_on_match'] ?? true,
      remindBeforeCommute: json['remind_before_commute'] ?? true,
      weeklyReminder: json['weekly_reminder'] ?? true,
      seats: json['seats'] ?? 4,
      autoAccept: json['auto_accept'] ?? false,
      recurringRide: json['recurring_ride'] ?? true,
      allowedDelay: json['allowed_delay'] ?? 5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'office_days': officeDays,
      'pickup_address': pickupAddress,
      'pickup_lat': pickupLat,
      'pickup_lng': pickupLng,
      'home_address': homeAddress,
      'home_lat': homeLat,
      'home_lng': homeLng,
      'office_address': officeAddress,
      'office_lat': officeLat,
      'office_lng': officeLng,
      'morning_start': morningStart,
      'morning_end': morningEnd,
      'evening_start': eveningStart,
      'evening_end': eveningEnd,
      'walking_radius': walkingRadius,
      'pickup_radius': pickupRadius,
      'notify_on_match': notifyOnMatch,
      'remind_before_commute': remindBeforeCommute,
      'weekly_reminder': weeklyReminder,
      'seats': seats,
      'auto_accept': autoAccept,
      'recurring_ride': recurringRide,
      'allowed_delay': allowedDelay,
    };
  }

  CommutePreferenceModel copyWith({
    String? userId,
    List<String>? officeDays,
    String? pickupAddress,
    double? pickupLat,
    double? pickupLng,
    String? homeAddress,
    double? homeLat,
    double? homeLng,
    String? officeAddress,
    double? officeLat,
    double? officeLng,
    String? morningStart,
    String? morningEnd,
    String? eveningStart,
    String? eveningEnd,
    int? walkingRadius,
    int? pickupRadius,
    bool? notifyOnMatch,
    bool? remindBeforeCommute,
    bool? weeklyReminder,
    int? seats,
    bool? autoAccept,
    bool? recurringRide,
    int? allowedDelay,
  }) {
    return CommutePreferenceModel(
      userId: userId ?? this.userId,
      officeDays: officeDays ?? this.officeDays,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      homeAddress: homeAddress ?? this.homeAddress,
      homeLat: homeLat ?? this.homeLat,
      homeLng: homeLng ?? this.homeLng,
      officeAddress: officeAddress ?? this.officeAddress,
      officeLat: officeLat ?? this.officeLat,
      officeLng: officeLng ?? this.officeLng,
      morningStart: morningStart ?? this.morningStart,
      morningEnd: morningEnd ?? this.morningEnd,
      eveningStart: eveningStart ?? this.eveningStart,
      eveningEnd: eveningEnd ?? this.eveningEnd,
      walkingRadius: walkingRadius ?? this.walkingRadius,
      pickupRadius: pickupRadius ?? this.pickupRadius,
      notifyOnMatch: notifyOnMatch ?? this.notifyOnMatch,
      remindBeforeCommute: remindBeforeCommute ?? this.remindBeforeCommute,
      weeklyReminder: weeklyReminder ?? this.weeklyReminder,
      seats: seats ?? this.seats,
      autoAccept: autoAccept ?? this.autoAccept,
      recurringRide: recurringRide ?? this.recurringRide,
      allowedDelay: allowedDelay ?? this.allowedDelay,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CommutePreferenceModel &&
        other.userId == userId &&
        listEquals(other.officeDays,
            officeDays) && // 2. Swapped optimized foundation platform tool bindings
        other.pickupAddress == pickupAddress &&
        other.pickupLat == pickupLat &&
        other.pickupLng == pickupLng &&
        other.homeAddress == homeAddress &&
        other.homeLat == homeLat &&
        other.homeLng == homeLng &&
        other.officeAddress == officeAddress &&
        other.officeLat == officeLat &&
        other.officeLng == officeLng &&
        other.morningStart == morningStart &&
        other.morningEnd == morningEnd &&
        other.eveningStart == eveningStart &&
        other.eveningEnd == eveningEnd &&
        other.walkingRadius == walkingRadius &&
        other.pickupRadius == pickupRadius &&
        other.notifyOnMatch == notifyOnMatch &&
        other.remindBeforeCommute == remindBeforeCommute &&
        other.weeklyReminder == weeklyReminder &&
        other.seats == seats &&
        other.autoAccept == autoAccept &&
        other.recurringRide == recurringRide &&
        other.allowedDelay == allowedDelay;
  }

  @override
  int get hashCode {
    return userId.hashCode ^
        officeDays.fold<int>(0, (prev, element) => prev ^ element.hashCode) ^
        pickupAddress.hashCode ^
        pickupLat.hashCode ^
        pickupLng.hashCode ^
        homeAddress.hashCode ^
        homeLat.hashCode ^
        homeLng.hashCode ^
        officeAddress.hashCode ^
        officeLat.hashCode ^
        officeLng.hashCode ^
        morningStart.hashCode ^
        morningEnd.hashCode ^
        eveningStart.hashCode ^
        eveningEnd.hashCode ^
        walkingRadius.hashCode ^
        pickupRadius.hashCode ^
        notifyOnMatch.hashCode ^
        remindBeforeCommute.hashCode ^
        weeklyReminder.hashCode ^
        seats.hashCode ^
        autoAccept.hashCode ^
        recurringRide.hashCode ^
        allowedDelay.hashCode;
  }
}

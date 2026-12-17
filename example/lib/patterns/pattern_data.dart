import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

// The sample data of the screen patterns: a fictional municipal services
// app. None of it is a real service.

/// "Today" for the sample data, so dates and periods don't drift.
final DateTime kPatternToday = DateTime(2026, 12, 17);

/// A service the sample app offers.
enum ServiceKind {
  buildingPermit(SDGAIconsStroke.building03, fee: 300, days: 5),
  shopLicence(SDGAIconsStroke.store01, fee: 500, days: 3),
  eventPermit(SDGAIconsStroke.calendar03, fee: 200, days: 7),
  issueReport(SDGAIconsStroke.flag02, fee: 0, days: 2);

  const ServiceKind(this.icon, {required this.fee, required this.days});

  final IconData icon;

  /// The fee in Saudi riyals; 0 is free.
  final int fee;

  /// The processing time in working days.
  final int days;

  String title(AppLocalizations l10n) => switch (this) {
    ServiceKind.buildingPermit => l10n.patternServiceBuildingPermit,
    ServiceKind.shopLicence => l10n.patternServiceShopLicence,
    ServiceKind.eventPermit => l10n.patternServiceEventPermit,
    ServiceKind.issueReport => l10n.patternServiceIssueReport,
  };

  String description(AppLocalizations l10n) => switch (this) {
    ServiceKind.buildingPermit => l10n.patternServiceBuildingPermitDescription,
    ServiceKind.shopLicence => l10n.patternServiceShopLicenceDescription,
    ServiceKind.eventPermit => l10n.patternServiceEventPermitDescription,
    ServiceKind.issueReport => l10n.patternServiceIssueReportDescription,
  };

  /// The fee as a widget: "Free", or the amount with the Riyal sign on its
  /// left in both languages ([SDGAAmount]).
  Widget feeValue(AppLocalizations l10n) =>
      fee == 0 ? Text(l10n.patternFeeFree) : SDGAAmount(fee);
}

/// Where a request is in its life.
enum RequestStatus {
  inReview(SDGATagStatus.info),
  actionRequired(SDGATagStatus.warning),
  completed(SDGATagStatus.success),
  rejected(SDGATagStatus.error),
  cancelled(SDGATagStatus.neutral);

  const RequestStatus(this.tagStatus);

  final SDGATagStatus tagStatus;

  /// Whether the request is still being worked on.
  bool get isOpen =>
      this == RequestStatus.inReview || this == RequestStatus.actionRequired;

  String label(AppLocalizations l10n) => switch (this) {
    RequestStatus.inReview => l10n.patternStatusInReview,
    RequestStatus.actionRequired => l10n.patternStatusActionRequired,
    RequestStatus.completed => l10n.patternStatusCompleted,
    RequestStatus.rejected => l10n.patternStatusRejected,
    RequestStatus.cancelled => l10n.patternStatusCancelled,
  };
}

/// A request the user sent.
@immutable
class ServiceRequest {
  const ServiceRequest({
    required this.number,
    required this.kind,
    required this.status,
    required this.submitted,
  });

  final String number;
  final ServiceKind kind;
  final RequestStatus status;
  final DateTime submitted;

  ServiceRequest copyWith({RequestStatus? status}) => ServiceRequest(
    number: number,
    kind: kind,
    status: status ?? this.status,
    submitted: submitted,
  );
}

/// The user's requests, newest first.
final List<ServiceRequest> sampleRequests = [
  ServiceRequest(
    number: 'REQ-2026-04815',
    kind: ServiceKind.buildingPermit,
    status: RequestStatus.actionRequired,
    submitted: DateTime(2026, 12, 14),
  ),
  ServiceRequest(
    number: 'REQ-2026-04702',
    kind: ServiceKind.issueReport,
    status: RequestStatus.inReview,
    submitted: DateTime(2026, 12, 9),
  ),
  ServiceRequest(
    number: 'REQ-2026-03977',
    kind: ServiceKind.shopLicence,
    status: RequestStatus.completed,
    submitted: DateTime(2026, 11, 3),
  ),
  ServiceRequest(
    number: 'REQ-2026-02564',
    kind: ServiceKind.eventPermit,
    status: RequestStatus.rejected,
    submitted: DateTime(2026, 8, 21),
  ),
  ServiceRequest(
    number: 'REQ-2026-01139',
    kind: ServiceKind.issueReport,
    status: RequestStatus.completed,
    submitted: DateTime(2026, 4, 2),
  ),
  ServiceRequest(
    number: 'REQ-2025-09310',
    kind: ServiceKind.eventPermit,
    status: RequestStatus.cancelled,
    submitted: DateTime(2025, 10, 28),
  ),
];

/// The first sample request with [status].
ServiceRequest sampleRequestWith(RequestStatus status) =>
    sampleRequests.firstWhere(
      (r) => r.status == status,
      orElse: () => sampleRequests.first.copyWith(status: status),
    );

/// The cities the forms offer.
enum City { riyadh, jeddah, makkah, dammam }

extension CityLabel on City {
  String label(AppLocalizations l10n) => switch (this) {
    City.riyadh => l10n.patternCityRiyadh,
    City.jeddah => l10n.patternCityJeddah,
    City.makkah => l10n.patternCityMakkah,
    City.dammam => l10n.patternCityDammam,
  };
}

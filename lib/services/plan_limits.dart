/// Single source of truth for Free plan limits shown in the UI, paywall and
/// enforced by services. PRO has no limits for any of these values.
///
/// Limits only gate creating *new* active data — existing entries always stay
/// viewable, editable and archivable, even above the current Free limit.
abstract final class PlanLimits {
  static const freeAquariums = 1;
  static const freeTankPhotos = 5;
  static const freeFertilizerActiveItems = 2;
  static const freeActiveReminders = 2;
  static const freeScansPerPeriod = 1;
  static const freeScanPeriodDays = 7;
  static const freeScanHistoryFullEntries = 2;
}

class AppConstants {
  static const String appName = 'TruckDispatch Pro';
  static const String appVersion = '1.0.0+1';

  // Database
  static const String dbName = 'truck_dispatch.db';
  static const int dbVersion = 2; // Incremented for activity_logs table

  // Maps
  static const double defaultZoom = 8.0;
  static const double detailZoom = 14.0;

  // Timeouts
  static const int locationUpdateInterval = 30;
  static const int apiTimeout = 30;

  // Pagination
  static const int pageSize = 20;

  // HOS Limits (Hours of Service)
  static const double maxDrivingHours = 11.0;
  static const double maxDutyHours = 14.0;
  static const double requiredRestHours = 10.0;

  // Colors for status
  static const String statusPending = 'pending';
  static const String statusAssigned = 'assigned';
  static const String statusPickedUp = 'pickedUp';
  static const String statusInTransit = 'inTransit';
  static const String statusDelivered = 'delivered';
  static const String statusCancelled = 'cancelled';
}
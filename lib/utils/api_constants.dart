class ApiConstants {
  static const String baseUrl = "https://carpool-backend-uwvg.onrender.com";

  // Auth
  static const String login = "$baseUrl/auth/login";
  static const String sendOtp = "$baseUrl/auth/send-otp";
  static const String verifyOtp = "$baseUrl/auth/verify-otp";
  static const String setPassword = "$baseUrl/auth/set-password";
  static const String completeProfile = "$baseUrl/auth/complete-profile";
  static const String me = "$baseUrl/auth/me";
  static const String refresh = "$baseUrl/auth/refresh";
  static const String logout = "$baseUrl/auth/logout";

  // Rides
  static const String createRide = "$baseUrl/rides/create";
  static const String searchRide = "$baseUrl/rides/search";
  static const String rideRequest = "$baseUrl/rides/request";
  static const String driverRequests = "$baseUrl/rides/driver/requests";
  static const String passengerRequests = "$baseUrl/rides/passenger/requests";
  static const String acceptRide = "$baseUrl/rides/request/accept";
  static const String rejectRide = "$baseUrl/rides/request/reject";
}

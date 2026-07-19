class RiderRideModel {
  final String id;
  final String name;
  final String dept;
  final String eta;
  final String carName;
  final String carNo;
  final int emptySeats;
  final String carColor;
  final String role;
  final double rating;
  final String reliability;
  final String routeMatch;
  final String status;
  final String photoUrl;

  RiderRideModel({
    required this.id,
    required this.name,
    required this.dept,
    required this.eta,
    required this.carName,
    required this.carNo,
    required this.emptySeats,
    required this.carColor,
    this.role = 'Software Engineer',
    this.rating = 4.9,
    this.reliability = '98%',
    this.routeMatch = '92%',
    this.status = 'ACTIVE',
    this.photoUrl =
        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
  });

  factory RiderRideModel.fromMap(Map<String, dynamic> data) {
    return RiderRideModel(
      id: data['id']?.toString() ?? '',
      name: data['name'] ?? 'ST Employee',
      dept: data['dept'] ?? 'Technical Team',
      eta: data['eta'] ?? '-- mins',
      carName: data['car_name'] ?? data['carName'] ?? 'Vehicle',
      carNo: data['car_no'] ?? data['carNo'] ?? '',
      emptySeats: int.tryParse(data['empty_seats']?.toString() ??
              data['emptySeats']?.toString() ??
              '0') ??
          0,
      carColor: data['car_color'] ?? data['carColor'] ?? 'White',
      role: data['role'] ?? 'Software Engineer',
      rating: double.tryParse(data['rating']?.toString() ?? '5.0') ?? 5.0,
      reliability: data['reliability'] ?? '100%',
      routeMatch: data['route_match'] ?? data['routeMatch'] ?? '100%',
      status: data['status'] ?? 'ACTIVE',
      photoUrl: data['photo_url'] ?? data['photoUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dept': dept,
      'eta': eta,
      'carName': carName,
      'carNo': carNo,
      'emptySeats': emptySeats,
      'carColor': carColor,
      'role': role,
      'rating': rating,
      'reliability': reliability,
      'routeMatch': routeMatch,
      'status': status,
      'photoUrl': photoUrl,
    };
  }
}

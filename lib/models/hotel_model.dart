class Hotel {
  final String name;
  final String imageUrl;
  final String propertyCode;
  final String price;
  final String city;
  final int star;
  final bool showDetails;

  Hotel({
    required this.name,
    required this.imageUrl,
    required this.propertyCode,
    required this.price,
    required this.city,
    required this.star,
    this.showDetails = true,
  });

  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      name: json['propertyName'] ?? 'Unknown',
      imageUrl: json['propertyImage'] ?? '',
      propertyCode: json['propertyCode'] ?? '',
      price: json['staticPrice']?['displayAmount'] ?? 'N/A',
      city: json['propertyPoliciesAndAmmenities']?['data']?['city'] ?? '',
      star: json['propertyStar'] ?? 0,
    );
  }

  factory Hotel.fromSearchJson(Map<String, dynamic> json) {
    return Hotel(
      name: json['propertyName'] ?? json['valueToDisplay'] ?? 'Unknown',
      imageUrl: '',
      propertyCode: json['searchArray']?['query']?[0] ?? '',
      price: 'N/A',
      city: json['address']?['city'] ?? '',
      star: 0,
    );
  }
}

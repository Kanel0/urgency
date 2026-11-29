class Profile {
  const Profile({
    required this.name,
    required this.phone,
    required this.address,
    required this.verified,
    required this.pin,
    required this.emitterId,
  });

  final String name;
  final String phone;
  final String address;
  final bool verified;
  final String pin;
  final String emitterId;

  factory Profile.empty() => const Profile(
    name: '',
    phone: '',
    address: '',
    verified: false,
    pin: '1234',
    emitterId: 'EM-0421',
  );

  bool get isComplete =>
      verified && name.trim().isNotEmpty && phone.trim().isNotEmpty;

  Profile copyWith({
    String? name,
    String? phone,
    String? address,
    bool? verified,
    String? pin,
    String? emitterId,
  }) {
    return Profile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      verified: verified ?? this.verified,
      pin: pin ?? this.pin,
      emitterId: emitterId ?? this.emitterId,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'address': address,
    'verified': verified,
    'pin': pin,
    'emitterId': emitterId,
  };

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      verified: json['verified'] as bool? ?? false,
      pin: json['pin'] as String? ?? '1234',
      emitterId: json['emitterId'] as String? ?? 'EM-0421',
    );
  }
}

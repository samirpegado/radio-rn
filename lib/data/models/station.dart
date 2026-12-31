class Station {
  const Station({
    required this.id,
    required this.slug,
    required this.name,
    required this.city,
    required this.streamUrl,
    this.frequency,
    this.band,
    this.streamUrlBackup,
    this.websiteUrl,
    this.logoUrl,
    this.genre,
    this.sortOrder = 0,
  });

  final String id;
  final String slug;
  final String name;
  final String city;
  final String? frequency;
  final String? band;
  final String streamUrl;
  final String? streamUrlBackup;
  final String? websiteUrl;
  final String? logoUrl;
  final String? genre;
  final int sortOrder;

  String get subtitle {
    final parts = <String>[
      city,
      if (frequency != null && frequency!.trim().isNotEmpty) frequency!,
    ];
    return parts.join(' · ');
  }

  factory Station.fromJson(Map<String, dynamic> json) {
    return Station(
      id: json['id'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
      city: json['city'] as String,
      frequency: json['frequency'] as String?,
      band: json['band'] as String?,
      streamUrl: json['stream_url'] as String,
      streamUrlBackup: json['stream_url_backup'] as String?,
      websiteUrl: json['website_url'] as String?,
      logoUrl: json['logo_url'] as String?,
      genre: json['genre'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'name': name,
        'city': city,
        'frequency': frequency,
        'band': band,
        'stream_url': streamUrl,
        'stream_url_backup': streamUrlBackup,
        'website_url': websiteUrl,
        'logo_url': logoUrl,
        'genre': genre,
        'sort_order': sortOrder,
      };
}

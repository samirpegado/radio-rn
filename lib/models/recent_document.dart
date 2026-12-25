class RecentDocument {
  const RecentDocument({
    required this.id,
    required this.path,
    required this.name,
    required this.page,
    required this.pageCount,
    required this.openedAt,
    this.favorite = false,
    this.bookmarkedPage,
  });

  final String id;
  final String path;
  final String name;
  final int page;
  final int pageCount;
  final DateTime openedAt;
  final bool favorite;
  final int? bookmarkedPage;

  RecentDocument copyWith({
    String? path,
    String? name,
    int? page,
    int? pageCount,
    DateTime? openedAt,
    bool? favorite,
    int? bookmarkedPage,
    bool clearBookmark = false,
  }) {
    return RecentDocument(
      id: id,
      path: path ?? this.path,
      name: name ?? this.name,
      page: page ?? this.page,
      pageCount: pageCount ?? this.pageCount,
      openedAt: openedAt ?? this.openedAt,
      favorite: favorite ?? this.favorite,
      bookmarkedPage:
          clearBookmark ? null : (bookmarkedPage ?? this.bookmarkedPage),
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'path': path,
        'name': name,
        'page': page,
        'pageCount': pageCount,
        'openedAt': openedAt.toIso8601String(),
        'favorite': favorite,
        'bookmarkedPage': bookmarkedPage,
      };

  factory RecentDocument.fromJson(Map<String, Object?> json) {
    return RecentDocument(
      id: json['id']! as String,
      path: json['path']! as String,
      name: json['name']! as String,
      page: _asInt(json['page']),
      pageCount: _asInt(json['pageCount']),
      openedAt: DateTime.parse(json['openedAt']! as String),
      favorite: json['favorite'] as bool? ?? false,
      bookmarkedPage: json['bookmarkedPage'] == null
          ? null
          : _asInt(json['bookmarkedPage']),
    );
  }
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.parse('$value');
}

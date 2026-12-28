/// Server-side pagination query parameters.
class PaginationParams {
  const PaginationParams({required this.limit, required this.offset});

  final int limit;
  final int offset;

  factory PaginationParams.fromUri(Uri uri, {int defaultLimit = 50, int maxLimit = 200}) {
    final rawLimit = int.tryParse(uri.queryParameters['limit'] ?? '') ?? defaultLimit;
    final rawOffset = int.tryParse(uri.queryParameters['offset'] ?? '') ?? 0;
    final limit = rawLimit.clamp(1, maxLimit);
    final offset = rawOffset < 0 ? 0 : rawOffset;
    return PaginationParams(limit: limit, offset: offset);
  }

  Map<String, dynamic> meta(int total) => {
        'total': total,
        'limit': limit,
        'offset': offset,
        'hasMore': offset + limit < total,
      };
}

import '../../domain/entities/site_links_entity.dart';

abstract final class SiteLinksModel {
  static SiteLinksEntity fromJson(dynamic json) {
    if (json is! Map) return const SiteLinksEntity();
    return SiteLinksEntity(
      networks: {
        for (final entry in json.entries)
          if (entry.key != 'whatsapp' &&
              entry.value is String &&
              (entry.value as String).startsWith('https://'))
            entry.key.toString(): entry.value as String,
      },
      whatsapp: json['whatsapp']?.toString() ?? '',
    );
  }
}

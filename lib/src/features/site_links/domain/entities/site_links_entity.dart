/// MedDesk's own accounts, set by the admin in the dashboard. Only the ones
/// with a value are here.
class SiteLinksEntity {
  const SiteLinksEntity({this.networks = const {}, this.whatsapp = ''});

  /// Network key, such as `facebook`, to the page's address.
  final Map<String, String> networks;

  /// Digits with the country code, or empty.
  final String whatsapp;

  bool get isEmpty => networks.isEmpty && whatsapp.isEmpty;
}

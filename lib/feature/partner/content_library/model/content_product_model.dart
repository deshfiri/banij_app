import '../../../../constants/image_const.dart';

/// The kinds of marketing content, in display order.
enum ContentType {
  video('Videos', 'Video'),
  poster('Posters', 'Poster'),
  image('Images', 'Image'),
  text('Text', 'Text'),
  link('Links', 'Link');

  final String label;

  /// The label for just one.
  final String singular;

  const ContentType(this.label, this.singular);
}

/// A product and how much marketing content there is for it.
class ContentProductModel {
  final String id;
  final String name;

  /// The product's Banij code.
  final String bpc;

  /// Web address of its picture, or an asset path for the sample products.
  final String? image;

  /// How many of each kind there are; a kind left out has none.
  final Map<ContentType, int> counts;

  /// How many of them are new to the partner.
  final int newCount;
  final DateTime latestReleaseAt;

  const ContentProductModel({
    required this.id,
    required this.name,
    required this.bpc,
    this.image,
    required this.counts,
    this.newCount = 0,
    required this.latestReleaseAt,
  });

  int countOf(ContentType type) => counts[type] ?? 0;

  /// The kinds it has something of.
  List<ContentType> get types => ContentType.values.where((type) => countOf(type) > 0).toList();

  int get total => counts.values.fold(0, (sum, count) => sum + count);

  static List<ContentProductModel> sampleProducts() {
    final now = DateTime.now();
    return [
      ContentProductModel(
        id: '1',
        name: '360° Rotating Instant Electric Water Heater Tap with Hand Shower & Digital Temperature Display',
        bpc: 'E748JRRUQ',
        image: dummyTapImage,
        counts: const {ContentType.video: 3},
        newCount: 3,
        latestReleaseAt: now.subtract(const Duration(days: 1)),
      ),
      ContentProductModel(
        id: '2',
        name: 'VOF Dual Speed Portable Electric Mini Sewing Machine',
        bpc: 'HEPES4GL2',
        image: dummySewingMachineImage,
        counts: const {ContentType.video: 4},
        newCount: 2,
        latestReleaseAt: now.subtract(const Duration(days: 2)),
      ),
      ContentProductModel(
        id: '3',
        name: 'L-S60 Mini Tactical LED',
        bpc: 'LS60TAC7Q',
        image: dummyFlashlightImage,
        counts: const {
          ContentType.video: 1,
          ContentType.poster: 4,
          ContentType.image: 12,
          ContentType.text: 2,
          ContentType.link: 1,
        },
        latestReleaseAt: now.subtract(const Duration(days: 12)),
      ),
      ContentProductModel(
        id: '4',
        name: 'Smart Bluetooth Speaker Portable',
        bpc: 'SBS9PLK3D',
        image: dummySpeakerImage,
        counts: const {ContentType.poster: 2, ContentType.image: 6},
        latestReleaseAt: now.subtract(const Duration(days: 45)),
      ),
    ];
  }
}

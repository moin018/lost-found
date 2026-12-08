const List<String> kCategories = [
  'Electronics',
  'Wallet & Cards',
  'Keys',
  'Bags',
  'Clothing',
  'Documents',
  'Jewelry',
  'Pets',
  'Other',
];

String formatDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class ItemReport {
  final String id;
  final String type; // 'lost' or 'found'
  final String name;
  final String description;
  final String category;
  final DateTime date;
  final String location;
  final String? photoBase64;
  final String ownerId;
  final String ownerName;
  final DateTime createdAt;

  // Epic 4
  final String contact; // email or phone shown to other users
  final bool resolved;
  final DateTime? resolvedAt;

  const ItemReport({
    required this.id,
    required this.type,
    required this.name,
    required this.description,
    required this.category,
    required this.date,
    required this.location,
    this.photoBase64,
    required this.ownerId,
    required this.ownerName,
    required this.createdAt,
    this.contact = '',
    this.resolved = false,
    this.resolvedAt,
  });

  bool get isLost => type == 'lost';

  ItemReport copyWith({bool? resolved, DateTime? resolvedAt}) => ItemReport(
        id: id,
        type: type,
        name: name,
        description: description,
        category: category,
        date: date,
        location: location,
        photoBase64: photoBase64,
        ownerId: ownerId,
        ownerName: ownerName,
        createdAt: createdAt,
        contact: contact,
        resolved: resolved ?? this.resolved,
        resolvedAt: resolvedAt ?? this.resolvedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'name': name,
        'description': description,
        'category': category,
        'date': date.toIso8601String(),
        'location': location,
        'photoBase64': photoBase64,
        'ownerId': ownerId,
        'ownerName': ownerName,
        'createdAt': createdAt.toIso8601String(),
        'contact': contact,
        'resolved': resolved,
        'resolvedAt': resolvedAt?.toIso8601String(),
      };

  factory ItemReport.fromJson(Map<String, dynamic> j) => ItemReport(
        id: j['id'] as String,
        type: j['type'] as String,
        name: j['name'] as String,
        description: j['description'] as String,
        category: j['category'] as String,
        date: DateTime.parse(j['date'] as String),
        location: j['location'] as String,
        photoBase64: j['photoBase64'] as String?,
        ownerId: j['ownerId'] as String,
        ownerName: j['ownerName'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        contact: (j['contact'] as String?) ?? '',
        resolved: (j['resolved'] as bool?) ?? false,
        resolvedAt: j['resolvedAt'] == null
            ? null
            : DateTime.parse(j['resolvedAt'] as String),
      );
}

/// Epic 3 search + filter (pure function so it is easy to test).
/// [type]: 'all' | 'lost' | 'found'.  [category]: 'All' or a category.
/// [status]: 'all' | 'active' | 'resolved'.
List<ItemReport> filterItems(
  List<ItemReport> items, {
  String query = '',
  String type = 'all',
  String category = 'All',
  String status = 'all',
}) {
  final q = query.trim().toLowerCase();
  return items.where((i) {
    if (type != 'all' && i.type != type) return false;
    if (category != 'All' && i.category != category) return false;
    if (status == 'active' && i.resolved) return false;
    if (status == 'resolved' && !i.resolved) return false;
    if (q.isEmpty) return true;
    return i.name.toLowerCase().contains(q) ||
        i.description.toLowerCase().contains(q) ||
        i.location.toLowerCase().contains(q) ||
        i.category.toLowerCase().contains(q);
  }).toList();
}

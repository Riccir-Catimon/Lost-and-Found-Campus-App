// Data models and date helpers for the Campus Lost & Found app.
// Both FoundItem and ClaimRequest convert to plain Maps so Hive can store them directly.

enum ItemStatus {
  unclaimed('Unclaimed'),
  pendingClaim('Pending Claim'),
  claimed('Claimed');

  const ItemStatus(this.label);
  final String label;

  static ItemStatus fromName(String? value) {
    return ItemStatus.values.firstWhere(
      (ItemStatus s) => s.name == value,
      orElse: () => ItemStatus.unclaimed,
    );
  }
}

enum ClaimStatus {
  pending('Pending Review'),
  approved('Approved'),
  rejected('Rejected');

  const ClaimStatus(this.label);
  final String label;

  static ClaimStatus fromName(String? value) {
    return ClaimStatus.values.firstWhere(
      (ClaimStatus s) => s.name == value,
      orElse: () => ClaimStatus.pending,
    );
  }
}

const List<String> itemCategories = <String>[
  'Bags',
  'Electronics',
  'Keys',
  'Personal',
  'Accessories',
  'Other',
];

const List<String> dateRanges = <String>[
  'All Dates',
  'Last 7 Days',
  'Last 30 Days',
  'Older than 30 Days',
];

/// Formats a date like `Oct 25, 2024` for item cards and claim rows.
String formatDate(DateTime date) {
  const List<String> months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

class FoundItem {
  const FoundItem({
    required this.id,
    required this.title,
    required this.category,
    required this.location,
    required this.dateFound,
    required this.description,
    required this.status,
    this.photoBase64,
    this.photoName,
  });

  final String id;
  final String title;
  final String category;
  final String location;
  final DateTime dateFound;
  final String description;
  final ItemStatus status;
  final String? photoBase64;
  final String? photoName;

  FoundItem copyWith({
    ItemStatus? status,
    String? title,
    String? category,
    String? location,
    DateTime? dateFound,
    String? description,
    String? photoBase64,
    String? photoName,
  }) {
    return FoundItem(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      location: location ?? this.location,
      dateFound: dateFound ?? this.dateFound,
      description: description ?? this.description,
      status: status ?? this.status,
      photoBase64: photoBase64 ?? this.photoBase64,
      photoName: photoName ?? this.photoName,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'title': title,
        'category': category,
        'location': location,
        'dateFound': dateFound.toIso8601String(),
        'description': description,
        'status': status.name,
        'photoBase64': photoBase64,
        'photoName': photoName,
      };

  factory FoundItem.fromMap(Map<dynamic, dynamic> map) => FoundItem(
        id: map['id'] as String,
        title: map['title'] as String,
        category: map['category'] as String,
        location: map['location'] as String,
        dateFound: DateTime.parse(map['dateFound'] as String),
        description: map['description'] as String,
        status: ItemStatus.fromName(map['status'] as String?),
        photoBase64: map['photoBase64'] as String?,
        photoName: map['photoName'] as String?,
      );

  /// Checks whether this item matches the search text and active dropdowns.
  bool matches({
    required String query,
    required String categoryFilter,
    required String locationFilter,
    required String dateFilter,
    bool showClaimed = false,
  }) {
    if (!showClaimed && status == ItemStatus.claimed) return false;
    if (categoryFilter != 'All Categories' &&
        category.toLowerCase() != categoryFilter.toLowerCase()) {
      return false;
    }
    if (locationFilter != 'All Locations' &&
        location.toLowerCase() != locationFilter.toLowerCase()) {
      return false;
    }

    if (dateFilter != 'All Dates') {
      final DateTime now = DateTime.now();
      final int daysAgo = DateTime(now.year, now.month, now.day)
          .difference(DateTime(dateFound.year, dateFound.month, dateFound.day))
          .inDays;
      if (dateFilter == 'Last 7 Days' && daysAgo > 7) return false;
      if (dateFilter == 'Last 30 Days' && daysAgo > 30) return false;
      if (dateFilter == 'Older than 30 Days' && daysAgo <= 30) return false;
    }

    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        location.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q);
  }
}

class ClaimRequest {
  const ClaimRequest({
    required this.id,
    required this.itemId,
    required this.itemTitle,
    required this.claimantName,
    required this.studentIdNumber,
    required this.proofDescription,
    required this.idFileName,
    required this.submittedAt,
    required this.status,
  });

  final String id;
  final String itemId;
  final String itemTitle;
  final String claimantName;
  final String studentIdNumber;
  final String proofDescription;
  final String idFileName;
  final DateTime submittedAt;
  final ClaimStatus status;

  ClaimRequest copyWith({ClaimStatus? status}) {
    return ClaimRequest(
      id: id,
      itemId: itemId,
      itemTitle: itemTitle,
      claimantName: claimantName,
      studentIdNumber: studentIdNumber,
      proofDescription: proofDescription,
      idFileName: idFileName,
      submittedAt: submittedAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'itemId': itemId,
        'itemTitle': itemTitle,
        'claimantName': claimantName,
        'studentIdNumber': studentIdNumber,
        'proofDescription': proofDescription,
        'idFileName': idFileName,
        'submittedAt': submittedAt.toIso8601String(),
        'status': status.name,
      };

  factory ClaimRequest.fromMap(Map<dynamic, dynamic> map) => ClaimRequest(
        id: map['id'] as String,
        itemId: map['itemId'] as String,
        itemTitle: map['itemTitle'] as String,
        claimantName: map['claimantName'] as String,
        studentIdNumber: map['studentIdNumber'] as String,
        proofDescription: map['proofDescription'] as String,
        idFileName: map['idFileName'] as String,
        submittedAt: DateTime.parse(map['submittedAt'] as String),
        status: ClaimStatus.fromName(map['status'] as String?),
      );
}

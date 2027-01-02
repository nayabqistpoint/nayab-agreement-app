typedef DataMap = Map<String, dynamic>;
typedef DataList = List<DataMap>;

class CustomerDealModel {
  final String id;
  final String customerCnic;
  final String customerName;
  final String mobileModel;
  final String imei;
  final String totalAmount;
  final String advancePayment;
  final String monthlyInstallment;
  final String duration;
  final List<String> bundledTemplates;
  final Map<String, String> snapshotFieldValues;
  final DataMap rawOrderSnapshot;
  final DataList rawStockSnapshots;
  final String? deliveryPhotoPath;
  final String? signedDocPhotoPath;
  final List<String> deliveryPhotoPaths;
  final List<String> signedDocPhotoPaths;
  final List<String> audioPaths;
  final List<String> videoPaths;
  final List<String> attachmentPaths;
  final DataMap attachmentEdits;
  final String createdAt;
  final String updatedAt;
  final bool isSynced;
  final bool isDeleted;

  CustomerDealModel({
    required this.id,
    required this.customerCnic,
    required this.customerName,
    required this.mobileModel,
    required this.imei,
    required this.totalAmount,
    required this.advancePayment,
    required this.monthlyInstallment,
    required this.duration,
    required this.bundledTemplates,
    required this.snapshotFieldValues,
    DataMap? rawOrderSnapshot,
    DataList? rawStockSnapshots,
    this.deliveryPhotoPath,
    this.signedDocPhotoPath,
    List<String>? deliveryPhotoPaths,
    List<String>? signedDocPhotoPaths,
    List<String>? audioPaths,
    List<String>? videoPaths,
    List<String>? attachmentPaths,
    DataMap? attachmentEdits,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
    this.isDeleted = false,
  })  : rawOrderSnapshot = rawOrderSnapshot ?? const {},
        rawStockSnapshots = rawStockSnapshots ?? const [],
        deliveryPhotoPaths = deliveryPhotoPaths ??
            (deliveryPhotoPath != null && deliveryPhotoPath.trim().isNotEmpty
                ? [deliveryPhotoPath.trim()]
                : []),
        audioPaths = audioPaths ?? const [],
        videoPaths = videoPaths ?? const [],
        attachmentPaths = attachmentPaths ?? const [],
        attachmentEdits = attachmentEdits ?? const {},
        signedDocPhotoPaths = signedDocPhotoPaths ??
            (signedDocPhotoPath != null && signedDocPhotoPath.trim().isNotEmpty
                ? [signedDocPhotoPath.trim()]
                : []);

  DataMap toMap() {
    return {
      'id': id,
      'customerCnic': customerCnic,
      'customerName': customerName,
      'mobileModel': mobileModel,
      'imei': imei,
      'totalAmount': totalAmount,
      'advancePayment': advancePayment,
      'monthlyInstallment': monthlyInstallment,
      'duration': duration,
      'bundledTemplates': bundledTemplates,
      'snapshotFieldValues': snapshotFieldValues,
      'rawOrderSnapshot': rawOrderSnapshot,
      'rawStockSnapshots': rawStockSnapshots,
      'deliveryPhotoPath': deliveryPhotoPaths.isNotEmpty
          ? deliveryPhotoPaths.first
          : deliveryPhotoPath,
      'signedDocPhotoPath': signedDocPhotoPaths.isNotEmpty
          ? signedDocPhotoPaths.first
          : signedDocPhotoPath,
      'deliveryPhotoPaths': deliveryPhotoPaths,
      'signedDocPhotoPaths': signedDocPhotoPaths,
      'audioPaths': audioPaths,
      'videoPaths': videoPaths,
      'attachmentPaths': attachmentPaths,
      'attachmentEdits': attachmentEdits,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isSynced': isSynced,
      'isDeleted': isDeleted,
    };
  }

  factory CustomerDealModel.fromMap(Map<dynamic, dynamic> map) {
    final singleDeliv = map['deliveryPhotoPath']?.toString();
    final singleSigned = map['signedDocPhotoPath']?.toString();
    final List<String> delivList = map['deliveryPhotoPaths'] is List
        ? (map['deliveryPhotoPaths'] as List)
            .map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList()
        : (singleDeliv != null && singleDeliv.trim().isNotEmpty
            ? [singleDeliv.trim()]
            : []);
    final List<String> signedList = map['signedDocPhotoPaths'] is List
        ? (map['signedDocPhotoPaths'] as List)
            .map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList()
        : (singleSigned != null && singleSigned.trim().isNotEmpty
            ? [singleSigned.trim()]
            : []);

    final DataMap parsedRawOrder = map['rawOrderSnapshot'] is Map
        ? DataMap.from(map['rawOrderSnapshot'] as Map)
        : const {};

    final DataList parsedRawStocks = [];
    if (map['rawStockSnapshots'] is List) {
      for (final s in (map['rawStockSnapshots'] as List)) {
        if (s is Map) {
          parsedRawStocks.add(DataMap.from(s));
        }
      }
    }

    return CustomerDealModel(
      id: map['id']?.toString() ?? '',
      customerCnic: map['customerCnic']?.toString() ?? '',
      customerName: map['customerName']?.toString() ?? '',
      mobileModel: map['mobileModel']?.toString() ?? '',
      imei: map['imei']?.toString() ?? '',
      totalAmount: map['totalAmount']?.toString() ?? '',
      advancePayment: map['advancePayment']?.toString() ?? '',
      monthlyInstallment: map['monthlyInstallment']?.toString() ?? '',
      duration: map['duration']?.toString() ?? '',
      bundledTemplates: map['bundledTemplates'] != null
          ? List<String>.from(map['bundledTemplates'])
          : [],
      snapshotFieldValues: map['snapshotFieldValues'] != null
          ? Map<String, String>.from(map['snapshotFieldValues'])
          : {},
      rawOrderSnapshot: parsedRawOrder,
      rawStockSnapshots: parsedRawStocks,
      deliveryPhotoPath: delivList.isNotEmpty ? delivList.first : singleDeliv,
      signedDocPhotoPath:
          signedList.isNotEmpty ? signedList.first : singleSigned,
      deliveryPhotoPaths: delivList,
      signedDocPhotoPaths: signedList,
      audioPaths: map['audioPaths'] is List
          ? (map['audioPaths'] as List).map((e) => e.toString()).toList()
          : const [],
      videoPaths: map['videoPaths'] is List
          ? (map['videoPaths'] as List).map((e) => e.toString()).toList()
          : const [],
      attachmentPaths: map['attachmentPaths'] is List
          ? (map['attachmentPaths'] as List).map((e) => e.toString()).toList()
          : const [],
      attachmentEdits: map['attachmentEdits'] is Map
          ? DataMap.from(map['attachmentEdits'])
          : const {},
      createdAt: map['createdAt']?.toString() ?? '',
      updatedAt: map['updatedAt']?.toString() ?? '',
      isSynced: map['isSynced'] as bool? ?? false,
      isDeleted: map['isDeleted'] as bool? ?? false,
    );
  }

  CustomerDealModel copyWith({
    DataMap? rawOrderSnapshot,
    DataList? rawStockSnapshots,
    String? deliveryPhotoPath,
    String? signedDocPhotoPath,
    List<String>? deliveryPhotoPaths,
    List<String>? signedDocPhotoPaths,
    List<String>? audioPaths,
    List<String>? videoPaths,
    List<String>? attachmentPaths,
    DataMap? attachmentEdits,
    String? updatedAt,
    bool? isSynced,
  }) {
    final nextDelivList = deliveryPhotoPaths ?? this.deliveryPhotoPaths;
    final nextSignedList = signedDocPhotoPaths ?? this.signedDocPhotoPaths;
    return CustomerDealModel(
      id: id,
      customerCnic: customerCnic,
      customerName: customerName,
      mobileModel: mobileModel,
      imei: imei,
      totalAmount: totalAmount,
      advancePayment: advancePayment,
      monthlyInstallment: monthlyInstallment,
      duration: duration,
      bundledTemplates: bundledTemplates,
      snapshotFieldValues: snapshotFieldValues,
      rawOrderSnapshot: rawOrderSnapshot ?? this.rawOrderSnapshot,
      rawStockSnapshots: rawStockSnapshots ?? this.rawStockSnapshots,
      deliveryPhotoPath: nextDelivList.isNotEmpty
          ? nextDelivList.first
          : (deliveryPhotoPath ?? this.deliveryPhotoPath),
      signedDocPhotoPath: nextSignedList.isNotEmpty
          ? nextSignedList.first
          : (signedDocPhotoPath ?? this.signedDocPhotoPath),
      deliveryPhotoPaths: nextDelivList,
      signedDocPhotoPaths: nextSignedList,
      audioPaths: audioPaths ?? this.audioPaths,
      videoPaths: videoPaths ?? this.videoPaths,
      attachmentPaths: attachmentPaths ?? this.attachmentPaths,
      attachmentEdits: attachmentEdits ?? this.attachmentEdits,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      isDeleted: isDeleted,
    );
  }
}
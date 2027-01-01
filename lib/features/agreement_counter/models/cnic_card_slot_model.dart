class CnicCardSlotModel {
  String id;
  String title;
  String name;
  String cnic;
  String? frontUrl;
  String? backUrl;

  CnicCardSlotModel({
    required this.id,
    this.title = 'شناختی کارڈ',
    this.name = '',
    this.cnic = '',
    this.frontUrl,
    this.backUrl,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'name': name,
        'cnic': cnic,
        'frontUrl': frontUrl,
        'backUrl': backUrl,
      };

  factory CnicCardSlotModel.fromMap(Map<String, dynamic> map) =>
      CnicCardSlotModel(
        id: map['id']?.toString() ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        title: map['title']?.toString() ?? 'شناختی کارڈ',
        name: map['name']?.toString() ?? '',
        cnic: map['cnic']?.toString() ?? '',
        frontUrl: map['frontUrl']?.toString(),
        backUrl: map['backUrl']?.toString(),
      );
}

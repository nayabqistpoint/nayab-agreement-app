import '../../../core/constants/box_names.dart';
import '../../../core/database/hive_box_manager.dart';

class CnicHistoryMatch {
  final String profileId;
  final String cnic;
  final String displayName;
  final int asCustomerDeals;
  final int asGuarantorDeals;

  const CnicHistoryMatch({
    required this.profileId,
    required this.cnic,
    required this.displayName,
    required this.asCustomerDeals,
    required this.asGuarantorDeals,
  });

  int get totalDeals => asCustomerDeals + asGuarantorDeals;

  String get summaryLabel {
    final parts = <String>[];
    if (asCustomerDeals > 0) parts.add('گاہک: $asCustomerDeals');
    if (asGuarantorDeals > 0) parts.add('ضامن: $asGuarantorDeals');
    if (parts.isEmpty) return 'پروفائل موجود ہے';
    return 'سابقہ ریکارڈ (${parts.join(" | ")})';
  }
}

class CnicHistoryMatcherService {
  static String _digitsOnly(String raw) =>
      raw.replaceAll(RegExp(r'[^0-9]'), '');

  static CnicHistoryMatch? matchByCnic(String? rawCnic) {
    final clean = _digitsOnly(rawCnic ?? '');
    if (clean.length < 5) return null;

    String? matchedProfileId;
    String matchedName = '';
    String matchedCnic = rawCnic?.trim() ?? '';

    final custBox = HiveBoxManager.getBox(BoxNames.customersBox);
    for (final key in custBox.keys) {
      final raw = custBox.get(key);
      if (raw is! Map) continue;
      if (raw['isDeleted'] == true) continue;
      final storedCnic = _digitsOnly(raw['cnic']?.toString() ?? '');
      if (storedCnic == clean || _digitsOnly(key.toString()) == clean) {
        matchedProfileId = key.toString();
        matchedName = raw['fullName']?.toString() ?? '';
        matchedCnic = raw['cnic']?.toString() ?? matchedCnic;
        break;
      }
    }

    int custDeals = 0;
    int guarDeals = 0;
    final dealsBox = HiveBoxManager.getBox(BoxNames.customerDealsBox);
    for (final key in dealsBox.keys) {
      final raw = dealsBox.get(key);
      if (raw is! Map) continue;
      if (raw['isDeleted'] == true) continue;
      final dCustCnic = _digitsOnly(raw['customerCnic']?.toString() ?? '');
      final snap = raw['snapshotFieldValues'];
      final dGuarCnic = snap is Map
          ? _digitsOnly(snap['ضامن شناختی کارڈ']?.toString() ?? '')
          : '';
      if (dCustCnic == clean) custDeals++;
      if (dGuarCnic == clean) guarDeals++;
    }

    if (matchedProfileId == null && custDeals == 0 && guarDeals == 0) {
      return null;
    }

    return CnicHistoryMatch(
      profileId: matchedProfileId ?? clean,
      cnic: matchedCnic,
      displayName: matchedName,
      asCustomerDeals: custDeals,
      asGuarantorDeals: guarDeals,
    );
  }
}

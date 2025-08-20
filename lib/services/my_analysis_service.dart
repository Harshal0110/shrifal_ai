import 'package:cloud_firestore/cloud_firestore.dart';

class MyAnalysisService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = "my_analyses";

  static Stream<List<Map<String, dynamic>>> fetchAnalyses(String userId) {
    return _firestore
        .collection(_collection)
        .doc(userId)
        .snapshots()
        .map((doc) {
      final data = doc.data();
      if (data == null || data['analyses'] == null) return <Map<String, dynamic>>[];
      final list = List<Map<String, dynamic>>.from(data['analyses'] ?? []);
      return list;
    }).handleError((e) {
      print("Firebase fetch error: $e");
      return <Map<String, dynamic>>[];
    });
  }

  static Future<void> saveAnalysis(String userId, String stock, String summary) async {
    final userRef = _firestore.collection(_collection).doc(userId);
    final userDoc = await userRef.get();
    List existingAnalyses = userDoc.exists ? userDoc.get('analyses') ?? [] : [];

    if (existingAnalyses.length >= 10) {
      existingAnalyses.sort((a, b) {
        final tsA = a['localTime'] ?? 0;
        final tsB = b['localTime'] ?? 0;
        return tsA.compareTo(tsB);
      });
      existingAnalyses.removeAt(0);
    }

    existingAnalyses.add({
      'stock': stock,
      'summary': summary,
      'timestamp': FieldValue.serverTimestamp(),
      'localTime': DateTime.now().millisecondsSinceEpoch
    });

    await userRef.set({'analyses': existingAnalyses});
  }

  static Future<void> deleteAnalysis(String userId, int index) async {
    final userRef = _firestore.collection(_collection).doc(userId);
    final doc = await userRef.get();
    if (!doc.exists) return;

    List analyses = doc.get('analyses') ?? [];
    if (index >= 0 && index < analyses.length) {
      analyses.removeAt(index);
      await userRef.update({'analyses': analyses});
    }
  }
}

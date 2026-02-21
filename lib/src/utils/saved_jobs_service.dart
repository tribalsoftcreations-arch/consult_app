import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SavedJobsService {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  /// Save Job
  static Future<void> saveJob(String jobId) async {
    final uid = _auth.currentUser!.uid;

    await _firestore
        .collection('users')
        .doc(uid)
        .collection('savedJobs')
        .doc(jobId)
        .set({
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Remove Saved Job
  static Future<void> unsaveJob(String jobId) async {
    final uid = _auth.currentUser!.uid;

    await _firestore
        .collection('users')
        .doc(uid)
        .collection('savedJobs')
        .doc(jobId)
        .delete();
  }

  /// Check if saved
  static Stream<bool> isJobSaved(String jobId) {
    final uid = _auth.currentUser!.uid;

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('savedJobs')
        .doc(jobId)
        .snapshots()
        .map((doc) => doc.exists);
  }
}

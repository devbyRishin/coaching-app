import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // ─── AUTH ──────────────────────────────────────────────────────────────────

  static Future<String?> sendOTP(String phone) async {
    try {
      String? verificationId;
      await _auth.verifyPhoneNumber(
        phoneNumber: '+91$phone',
        verificationCompleted: (PhoneAuthCredential credential) {},
        verificationFailed: (FirebaseAuthException e) {},
        codeSent: (String id, int? resendToken) {
          verificationId = id;
        },
        codeAutoRetrievalTimeout: (String id) {},
      );
      return verificationId;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> verifyOTP(String verificationId, String otp) async {
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      await _auth.signInWithCredential(credential);
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> loginWithPassword(String phone, String password) async {
    try {
      // Get user email from phone
      QuerySnapshot snap = await _db
          .collection('users')
          .where('phone', isEqualTo: phone)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return false;
      String email = snap.docs.first['email'] ?? '$phone@shyamacademy.com';
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<void> logout() async {
    await _auth.signOut();
  }

  // ─── STUDENT ADMISSION ────────────────────────────────────────────────────

  static Future<String?> submitAdmission(Map<String, dynamic> data) async {
    try {
      // Generate admission number
      String admissionNo = 'SA${DateTime.now().millisecondsSinceEpoch}';
      data['admissionNo'] = admissionNo;
      data['createdAt'] = FieldValue.serverTimestamp();
      data['status'] = 'active';
      data['role'] = 'student';

      // Save to students collection
      DocumentReference ref = await _db.collection('students').add(data);

      // Also save to users collection for login
      await _db.collection('users').doc(ref.id).set({
        'uid': ref.id,
        'name': data['fullName'],
        'phone': data['fatherPhone'],
        'role': 'student',
        'admissionNo': admissionNo,
        'class': data['className'],
        'createdAt': FieldValue.serverTimestamp(),
      });

      return admissionNo;
    } catch (e) {
      return null;
    }
  }

  // ─── STAFF REGISTRATION ───────────────────────────────────────────────────

  static Future<bool> registerStaff(Map<String, dynamic> data) async {
    try {
      data['createdAt'] = FieldValue.serverTimestamp();
      data['status'] = 'active';

      // Create auth user
      String email = '${data['phone']}@shyamacademy.com';
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: data['password'],
      );

      data['uid'] = userCred.user!.uid;
      data.remove('password');

      await _db.collection('staff').doc(userCred.user!.uid).set(data);
      await _db.collection('users').doc(userCred.user!.uid).set({
        'uid': userCred.user!.uid,
        'name': data['fullName'],
        'phone': data['phone'],
        'role': data['role'] ?? 'teacher',
        'createdAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  // ─── ADMIN REGISTRATION ───────────────────────────────────────────────────

  static Future<bool> registerAdmin(Map<String, dynamic> data) async {
    try {
      String email = '${data['phone']}@shyamacademy.com';
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: data['password'],
      );

      data['uid'] = userCred.user!.uid;
      data['role'] = 'admin';
      data['createdAt'] = FieldValue.serverTimestamp();
      data.remove('password');

      await _db.collection('admins').doc(userCred.user!.uid).set(data);
      await _db.collection('users').doc(userCred.user!.uid).set({
        'uid': userCred.user!.uid,
        'name': data['fullName'],
        'phone': data['phone'],
        'role': 'admin',
        'createdAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  // ─── FILE UPLOAD ──────────────────────────────────────────────────────────

  static Future<String?> uploadFile(File file, String path) async {
    try {
      Reference ref = _storage.ref().child(path);
      UploadTask task = ref.putFile(file);
      TaskSnapshot snap = await task;
      return await snap.ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  // ─── MARKS ────────────────────────────────────────────────────────────────

  static Future<bool> saveMarks(Map<String, dynamic> data) async {
    try {
      data['createdAt'] = FieldValue.serverTimestamp();
      await _db.collection('marks').add(data);
      return true;
    } catch (e) {
      return false;
    }
  }

  static Stream<QuerySnapshot> getStudentMarks(String studentId) {
    return _db
        .collection('marks')
        .where('studentId', isEqualTo: studentId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // ─── GET DATA ─────────────────────────────────────────────────────────────

  static Stream<QuerySnapshot> getStudents() {
    return _db
        .collection('students')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  static Stream<QuerySnapshot> getStaff() {
    return _db
        .collection('staff')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  static Future<DocumentSnapshot?> getUserData(String uid, String role) async {
    try {
      String collection =
          role == 'student' ? 'students' : role == 'admin' ? 'admins' : 'staff';
      return await _db.collection(collection).doc(uid).get();
    } catch (e) {
      return null;
    }
  }

  // ─── NOTIFICATIONS ────────────────────────────────────────────────────────

  static Future<bool> sendNotification(Map<String, dynamic> data) async {
    try {
      data['createdAt'] = FieldValue.serverTimestamp();
      await _db.collection('notifications').add(data);
      return true;
    } catch (e) {
      return false;
    }
  }

  static Stream<QuerySnapshot> getNotifications(String targetClass) {
    return _db
        .collection('notifications')
        .where('targetClass', whereIn: [targetClass, 'all'])
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
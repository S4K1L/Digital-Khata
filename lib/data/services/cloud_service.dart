import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../firebase_options.dart';
import '../models/models.dart';

/// What the app needs from a cloud. Tests use a pretend one.
abstract class Remote {
  /// Null when there is no user yet.
  String? get uid;

  /// The khata is tied to a Google account and can come back on another phone.
  bool get linked;

  Future<void> signInQuietly();
  Future<void> send(List<Doc> docs);
  Future<List<Doc>> fetchAll();

  /// Ties this khata to a Google account. False if that account already has a khata.
  Future<bool> link();

  /// Signs in to the Google account last chosen in [link], or asks for one.
  Future<void> switchToGoogle();

  /// Proves the shopkeeper still holds the linked Google account.
  Future<void> confirmOwner();
}

class FirebaseRemote implements Remote {
  FirebaseRemote._();

  /// Null if Firebase has not been set up for this build, or does not run on this platform.
  static Future<FirebaseRemote?> start() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      // The phone keeps its own khata and its own list of what is unsent, so Firestore need not keep a second one.
      FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: false);
      return FirebaseRemote._();
    } catch (e) {
      debugPrint('No cloud copy: $e');
      return null;
    }
  }

  final _auth = FirebaseAuth.instance;
  AuthCredential? _chosen;
  bool _googleReady = false;

  @override
  String? get uid => _auth.currentUser?.uid;

  @override
  bool get linked => _auth.currentUser?.isAnonymous == false;

  @override
  Future<void> signInQuietly() async {
    if (_auth.currentUser == null) await _auth.signInAnonymously();
  }

  DocumentReference<Map<String, dynamic>> get _shop => FirebaseFirestore.instance.collection('shops').doc(uid!);

  @override
  Future<void> send(List<Doc> docs) {
    final batch = FirebaseFirestore.instance.batch();
    for (final d in docs) {
      batch.set(d.kind == Doc.shop ? _shop : _shop.collection(d.kind).doc(d.id), d.json);
    }
    return batch.commit();
  }

  @override
  Future<List<Doc>> fetchAll() async {
    const server = GetOptions(source: Source.server);
    final shop = await _shop.get(server);
    return [
      if (shop.data() case final data?) Doc(Doc.shop, Doc.shop, data),
      for (final kind in const [Doc.customers, Doc.goods, Doc.entries, Doc.wants])
        for (final d in (await _shop.collection(kind).get(server)).docs) Doc(kind, d.id, d.data()),
    ];
  }

  Future<AuthCredential> _google() async {
    if (!_googleReady) {
      await GoogleSignIn.instance.initialize();
      _googleReady = true;
    }
    final account = await GoogleSignIn.instance.authenticate();
    return GoogleAuthProvider.credential(idToken: account.authentication.idToken);
  }

  @override
  Future<bool> link() async {
    await signInQuietly();
    final credential = _chosen = await _google();
    try {
      await _auth.currentUser!.linkWithCredential(credential);
      _chosen = null;
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'credential-already-in-use' || e.code == 'email-already-in-use') return false;
      rethrow;
    }
  }

  @override
  Future<void> switchToGoogle() async {
    final credential = _chosen ?? await _google();
    _chosen = null;
    await _auth.signInWithCredential(credential);
  }

  @override
  Future<void> confirmOwner() async => _auth.currentUser!.reauthenticateWithCredential(await _google());
}

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_options.dart';
import 'store.dart';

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
      for (final kind in const [Doc.customers, Doc.goods, Doc.entries])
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

enum Safety {
  /// This build has no cloud.
  none,

  /// Copied, but only to a nameless account: it cannot come back on another phone.
  untied,

  /// Tied to Google, with entries still to send.
  waiting,
  safe,
}

/// Sends what changed on the phone to the cloud, whenever it can. The app never waits for it.
class Copier extends ChangeNotifier {
  Copier(this.store, this.remote, {this.patience = const Duration(seconds: 25)});

  final Store store;
  final Remote? remote;
  final Duration patience;

  Timer? _soon, _later;
  Future<bool>? _running;

  Safety get safety {
    final r = remote;
    if (r == null) return Safety.none;
    if (!r.linked || _bringing) return Safety.untied;
    return store.waiting == 0 ? Safety.safe : Safety.waiting;
  }

  /// A khata is on its way from Google. Nothing may be sent until it has arrived,
  /// or this phone's khata would be mixed into that one.
  bool get _bringing => store.note('bringing') == 'yes';

  DateTime? get lastCopy => DateTime.tryParse(store.note('lastCopy') ?? '');

  /// Called after every change. Several quick changes go together.
  void nudge() {
    if (remote == null) return;
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 4), copy);
  }

  /// True if everything has been sent.
  Future<bool> copy() => _running ??= _copy().whenComplete(() => _running = null);

  Future<bool> _copy() async {
    final r = remote;
    if (r == null || _bringing) return false;
    _later?.cancel();
    try {
      await r.signInQuietly().timeout(patience);
      if (store.note('cloudUser') != r.uid) {
        store.sendAllAgain();
        store.setNote('cloudUser', r.uid!);
      }
      for (var docs = store.unsent(); docs.isNotEmpty; docs = store.unsent()) {
        if (_bringing) return false;
        await r.send(docs).timeout(patience);
        store.sent(docs);
      }
      store.setNote('lastCopy', DateTime.now().toIso8601String());
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Copy will be tried again: $e');
      _later = Timer(const Duration(minutes: 5), copy);
      notifyListeners();
      return false;
    }
  }

  /// Ties the khata to Google. False means that account already has a khata, and nothing was changed.
  Future<bool> tie() async {
    if (_bringing) return false;
    final done = await remote!.link();
    if (done) unawaited(copy());
    notifyListeners();
    return done;
  }

  /// Brings the khata of a Google account to this phone, in place of the one here.
  /// False if the account has none; then this phone's khata is kept and becomes that account's.
  Future<bool> bringBack() async {
    final r = remote!, before = r.uid, unfinished = _bringing;
    store.setNote('bringing', 'yes');
    await _running;
    try {
      await r.switchToGoogle();
    } catch (_) {
      if (r.uid == before && !unfinished) store.setNote('bringing', 'no');
      rethrow;
    }
    final docs = await r.fetchAll();
    final found = docs.any((d) => d.kind == Doc.customers || d.kind == Doc.entries);
    if (found) {
      store.replaceWith(docs);
      store.setNote('cloudUser', r.uid!);
      store.setNote('lastCopy', DateTime.now().toIso8601String());
      store.setNote('bringing', 'no');
    } else {
      store.setNote('bringing', 'no');
      unawaited(copy());
    }
    notifyListeners();
    return found;
  }

  @override
  void dispose() {
    _soon?.cancel();
    _later?.cancel();
    super.dispose();
  }
}

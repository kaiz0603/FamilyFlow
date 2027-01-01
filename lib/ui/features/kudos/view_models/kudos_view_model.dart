import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../app/session.dart';
import '../../../../data/repositories/family_repository.dart';
import '../../../../data/repositories/kudos_repository.dart';
import '../../../../domain/models/family.dart';
import '../../../../domain/models/kudos.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../utils/result.dart';

/// Drives the Kudos Jar screen and, with a [limit] of 1, its Home card.
class KudosViewModel extends ChangeNotifier {
  KudosViewModel({
    required this._session,
    required this._families,
    required KudosRepository kudos,
    this.limit = 50,
  }) : _repo = kudos {
    _session.addListener(_sync);
    _sync();
  }

  final Session _session;
  final FamilyRepository _families;
  final KudosRepository _repo;
  final int limit;

  String? _fid;
  StreamSubscription<List<Member>?>? _membersSub;
  StreamSubscription<List<Kudos>>? _kudosSub;
  List<Member>? _members;
  List<Kudos>? _kudos;
  AppError? _error;

  UserProfile? get _me => _session.profile;

  /// False once this user is removed while the Kudos Jar is open.
  bool get hasFamily => _fid != null;

  /// Waits for the Members too, so no name shows as a former Member by mistake.
  bool get loaded => _members != null && (_kudos != null || _error != null);
  AppError? get error => _error;
  List<Kudos> get kudos => _kudos ?? const [];

  /// Everybody this user can thank.
  List<Member> get others => [
    for (final m in _members ?? const <Member>[])
      if (m.uid != _me?.uid) m,
  ];

  /// Null for a former Member.
  String? nameOf(String uid) =>
      _members?.where((m) => m.uid == uid).firstOrNull?.displayName;

  bool canDelete(Kudos k) =>
      _me?.role == Role.parent || _me?.uid == k.fromUid || _me?.uid == k.toUid;

  /// False, with nothing written, when the recipient or the text is not valid.
  Future<bool> send({required String toUid, required String text}) async {
    final fid = _fid;
    final uid = _me?.uid;
    if (fid == null ||
        uid == null ||
        !others.any((m) => m.uid == toUid) ||
        !Kudos.isValidText(text)) {
      return false;
    }
    return _report(
      await _repo.send(fid: fid, fromUid: uid, toUid: toUid, text: text),
    );
  }

  Future<void> delete(Kudos k) async {
    final fid = _fid;
    if (fid != null) _report(await _repo.delete(fid, k.id));
  }

  bool _report(Result<void> result) {
    if (result case Err(:final error)) {
      _error = error;
      notifyListeners();
      return false;
    }
    return true;
  }

  void _sync() {
    final fid = _me?.familyId;
    if (fid == _fid) return;
    _fid = fid;
    _membersSub?.cancel();
    _kudosSub?.cancel();
    _members = null;
    _kudos = null;
    _error = null;
    if (fid != null) {
      _membersSub = _families.watchMembers(fid, _me!.uid).listen((list) {
        _members = list ?? const [];
        notifyListeners();
      });
      _kudosSub = _repo
          .watchRecent(fid, limit: limit)
          .listen(
            (list) {
              _kudos = list;
              _error = null;
              notifyListeners();
            },
            onError: (Object e, StackTrace stack) {
              _error = caughtError(e, stack);
              notifyListeners();
            },
          );
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _session.removeListener(_sync);
    _membersSub?.cancel();
    _kudosSub?.cancel();
    super.dispose();
  }
}

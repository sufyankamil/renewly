/// A family (ADR 0004): up to [maxMembers] accounts that see what each member chooses to
/// share. Read from the copy sync keeps on the device.
class Family {
  const new({
    required this.id,
    required this.name,
    required this.members,
    required this.sharedByYou,
    required this.sharedByOthers,
  });

  /// Members per family, the creator included.
  static const maxMembers = 6;

  final String id;
  final String name;

  /// The owner first, then by when they joined.
  final List<FamilyMember> members;

  /// Documents and subscriptions the user shares.
  final int sharedByYou;

  /// Documents and subscriptions the others share with the user.
  final int sharedByOthers;

  /// The signed-in user's own entry, if sync has brought it in.
  FamilyMember? get you => members.where((m) => m.isYou).firstOrNull;

  /// Whether the signed-in user owns the family: only the owner invites and removes.
  bool get youOwn => you?.isOwner ?? false;

  bool get isFull => members.length >= maxMembers;

  /// The others' names, for "You'll stop seeing what Sara and Adam share".
  List<String> get otherNames => [
    for (final m in members)
      if (!m.isYou) m.displayName,
  ];
}

class FamilyMember {
  const new({
    required this.userId,
    required this.displayName,
    required this.isOwner,
    required this.joinedAt,
    required this.sharedCount,
    required this.isYou,
  });

  final String userId;

  /// The name they chose for the family ("Sara").
  final String displayName;
  final bool isOwner;
  final DateTime joinedAt;

  /// Documents and subscriptions they share.
  final int sharedCount;
  final bool isYou;
}

/// The family's open invite code.
class FamilyInvite {
  const new({required this.code, required this.expiresAt});

  /// 8 characters without look-alikes, e.g. `K7QM4XPA`.
  final String code;
  final DateTime expiresAt;

  /// How it is shown and shared: two groups of four, `K7QM-4XPA`.
  String get display => code.length == 8 ? '${code.substring(0, 4)}-${code.substring(4)}' : code;
}

/// What the join screen shows for a valid code before joining.
class InvitePreview {
  const new({required this.familyName, required this.memberNames});

  final String familyName;
  final List<String> memberNames;
}

/// Why a family action didn't work. The server's error codes, plus [offline] and [failed].
enum FamilyProblem {
  offline,
  notSignedIn,
  alreadyInFamily,
  notInFamily,
  notOwner,
  familyFull,
  inviteInvalid,
  failed,
}

class FamilyException implements Exception {
  const new(this.problem);

  final FamilyProblem problem;

  @override
  String toString() => 'FamilyException($problem)';
}

/// Invite codes as typed: case, spaces and the dash don't matter (like the server's
/// `normalize_invite_code`).
abstract final class InviteCodes {
  static const length = 8;
  static final _valid = RegExp(r'^[ABCDEFGHJKMNPQRSTUVWXYZ23456789]{8}$');

  static String normalize(String typed) => typed.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

  /// Whether [typed] could be a code, so the screen only asks the server about real ones.
  static bool looksValid(String typed) => _valid.hasMatch(normalize(typed));
}

/// A first guess at the name the family sees, from the account's email: "sara.k@mail.com"
/// gives "Sara". The user can change it before creating or joining.
abstract final class DisplayNames {
  static const maxLength = 40;

  static String suggest(String? email) {
    final local = (email ?? '').split('@').first;
    final first = local
        .split(RegExp(r'[._\-+0-9]'))
        .firstWhere((part) => part.isNotEmpty, orElse: () => '');
    if (first.isEmpty) return '';
    final name = first[0].toUpperCase() + first.substring(1).toLowerCase();
    return name.length > maxLength ? name.substring(0, maxLength) : name;
  }
}

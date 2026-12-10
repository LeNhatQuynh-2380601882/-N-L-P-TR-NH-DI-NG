import '../models/models.dart';

class Session {
  Session._();

  static final Session instance = Session._();

  static const int guestUserId = 1;

  NguoiDung? currentUser;

  int get currentUserId => currentUser?.maNguoiDung ?? guestUserId;
}

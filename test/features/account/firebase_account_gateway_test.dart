import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/account/data/firebase_account_gateway.dart';
import 'package:penny/features/account/data/google_account_sheet.dart';
import 'package:penny/features/account/domain/account_gateway.dart';

final class _Google implements GoogleAccountPicker {
  String? token = 'token';
  bool forgetFails = false;
  int forgotten = 0;

  @override
  Future<String?> pickIdToken() async => token;

  @override
  Future<void> forget() async {
    if (forgetFails) throw StateError('no Google');
    forgotten++;
  }
}

final class _Credential extends Fake implements UserCredential {
  _Credential(this.user);

  @override
  final User? user;

  @override
  AdditionalUserInfo? get additionalUserInfo => null;
}

final class _Info extends Fake implements UserInfo {
  @override
  String get providerId => 'google.com';
}

final class _User extends Fake implements User {
  String? refusal;

  @override
  String get uid => 'u1';

  @override
  List<UserInfo> get providerData => <UserInfo>[_Info()];

  @override
  Future<UserCredential> reauthenticateWithCredential(AuthCredential credential) async {
    if (refusal case final String code) throw FirebaseAuthException(code: code);

    return _Credential(this);
  }
}

final class _Auth extends Fake implements FirebaseAuth {
  final _User user = _User();
  final List<String?> tokens = <String?>[];
  bool signedOut = false;

  @override
  User? get currentUser => user;

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    tokens.add((credential as OAuthCredential).idToken);

    return _Credential(user);
  }

  @override
  Future<void> signOut() async => signedOut = true;
}

final class _Callable extends Fake implements HttpsCallable {
  _Callable(this.onCall);

  final void Function() onCall;

  @override
  Future<HttpsCallableResult<T>> call<T>([dynamic parameters]) async {
    onCall();

    return _Result<T>();
  }
}

final class _Result<T> extends Fake implements HttpsCallableResult<T> {}

final class _Functions extends Fake implements FirebaseFunctions {
  final List<String> called = <String>[];

  @override
  HttpsCallable httpsCallable(String name, {HttpsCallableOptions? options}) => _Callable(() => called.add(name));
}

void main() {
  late _Auth auth;
  late _Google google;
  late _Functions functions;
  late FirebaseAccountGateway gateway;

  setUp(() {
    auth = _Auth();
    google = _Google();
    functions = _Functions();
    gateway = FirebaseAccountGateway(auth, functions, google);
  });

  test('the Google account picked in the sheet signs in to Firebase; a closed sheet signs in nobody', () async {
    expect(await gateway.signIn(AccountProvider.google), 'u1');
    expect(auth.tokens, <String?>['token']);

    google.token = null;
    expect(await gateway.signIn(AccountProvider.google), isNull);
    expect(auth.tokens, hasLength(1));
  });

  test('deleting asks for the account again: closed keeps it, another account is refused, the same one deletes', () async {
    google.token = null;
    expect(await gateway.deleteAccount(), isFalse);

    google.token = 'token';
    auth.user.refusal = FirebaseAccountGateway.userMismatch;
    await expectLater(gateway.deleteAccount(), throwsA(isA<AccountMismatch>()));
    expect(functions.called, isEmpty);

    auth.user.refusal = null;
    expect(await gateway.deleteAccount(), isTrue);
    expect(functions.called, <String>[FirebaseAccountGateway.deleteUserData]);
  });

  test('signing out forgets the Google account too, and still signs out when that fails', () async {
    await gateway.signOut();
    expect(auth.signedOut, isTrue);
    expect(google.forgotten, 1);

    auth.signedOut = false;
    google.forgetFails = true;
    await gateway.signOut();
    expect(auth.signedOut, isTrue);
  });
}

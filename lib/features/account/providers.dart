import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/firebase/firebase_boot.dart';
import 'data/firebase_account_gateway.dart';
import 'domain/account_gateway.dart';

/// Null while Firebase is not configured: nothing may touch Firebase Auth then.
final Provider<AccountGateway?> accountGatewayProvider = Provider<AccountGateway?>(
  (Ref ref) => ref.watch(cloudReadyProvider) ? FirebaseAccountGateway(FirebaseAuth.instance, FirebaseFunctions.instanceFor(region: FirebaseBoot.functionsRegion)) : null,
);

final StreamProvider<String?> accountUidProvider = StreamProvider<String?>((Ref ref) {
  final AccountGateway? gateway = ref.watch(accountGatewayProvider);

  return gateway == null ? Stream<String?>.value(null) : gateway.watchUid();
});

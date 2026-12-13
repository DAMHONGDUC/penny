import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifications/providers.dart';
import 'permission_gateway.dart';

/// Overridden with a fake in tests.
final Provider<PermissionGateway> permissionGatewayProvider = Provider<PermissionGateway>((Ref ref) => ChannelPermissionGateway(ref.read(notificationGatewayProvider)));

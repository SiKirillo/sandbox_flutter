import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../../_common/common.dart';
import '../../_common/services/in_app/dialogs/in_app_dialogs_provider.dart';
import '../../_common/services/in_app/notifications/in_app_notification_provider.dart';
import '../../_common/services/in_app/toast/in_app_toast_provider.dart';
import '../../_common/services/logger/logger_service.dart';
import '../camera/camera.dart';
import '../health/health.dart';

part 'domain/demo_auth_repository.dart';
part 'presentation/screens/onboarding_screen.dart';
part 'presentation/screens/login_screen.dart';
part 'presentation/screens/register_screen.dart';
part 'presentation/screens/shell_chrome.dart';
part 'presentation/screens/home_screen.dart';
part 'presentation/screens/home_builder.dart';
part 'presentation/screens/account_screen.dart';
part 'presentation/screens/widget_gallery_screen.dart';
part 'presentation/dialogs/demo_gallery_dialog.dart';
part 'presentation/bottom_sheets/demo_gallery_bottom_sheet.dart';

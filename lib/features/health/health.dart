import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../_common/common.dart';
import '../../_common/services/logger/logger_service.dart';
import '../../_common/services/in_app/notifications/in_app_notification_provider.dart';
import '../../_common/services/in_app/toast/in_app_toast_provider.dart';

part 'domain/entities/health_activity_entity.dart';
part 'domain/entities/health_import_models.dart';
part 'domain/repositories/health_activity_repository.dart';
part 'services/health_connect_service.dart';
part 'presentation/screens/health_connect_screen.dart';

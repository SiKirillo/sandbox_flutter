import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:native_device_orientation/native_device_orientation.dart';
import 'package:path_provider/path_provider.dart';

export 'package:mobile_scanner/mobile_scanner.dart' show BarcodeFormat;

import '../../_common/common.dart';
import '../../_common/services/logger/logger_service.dart';
import '../../_common/services/in_app/dialogs/in_app_dialogs_provider.dart';
import '../../_common/services/in_app/notifications/in_app_notification_provider.dart';
import '../../_common/services/in_app/overlay/in_app_overlay_provider.dart';

part 'domain/entities/camera_settings_options.dart';
part 'domain/entities/camera_size_entity.dart';
part 'domain/entities/scanned_code_entity.dart';
part 'domain/entities/scanner_settings_options.dart';
part 'domain/repositories/camera_repository.dart';

part 'presentation/blocs/camera/camera_bloc.dart';
part 'presentation/blocs/camera/camera_events.dart';
part 'presentation/blocs/camera/camera_state.dart';
part 'presentation/blocs/scanner/scanner_bloc.dart';
part 'presentation/blocs/scanner/scanner_events.dart';
part 'presentation/blocs/scanner/scanner_state.dart';
part 'presentation/bottom_sheets/barcode_manual_bottom_sheet.dart';
part 'presentation/bottom_sheets/qr_code_bottom_sheet.dart';
part 'presentation/screens/camera_picture_preview_screen.dart';
part 'presentation/screens/camera_screen.dart';
part 'presentation/screens/scanner_screen.dart';
part 'presentation/widgets/camera_overlay_widgets.dart';
part 'presentation/widgets/picture_preview_card.dart';

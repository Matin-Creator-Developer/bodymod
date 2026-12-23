import 'dart:typed_data';
// ============================================================================
// BodyMod AI (بادی‌مود) — v8.2 Production Market Launch Edition
// Package: ir.matinmohammadi.bodymod
// Backend: Cloudflare Worker (https://server.matin-mohammadi.ir)
// Unified Single-File Native Flutter Architecture: lib/main.dart
// ============================================================================

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'store_billing.dart';

List<int> _bmG2J(int gy, int gm, int gd) {
  const m = [0,31,59,90,120,151,181,212,243,273,304,334];
  int g2 = (gm > 2) ? (gy + 1) : gy;
  int d = 355666 + (365 * gy) + ((g2 + 3) ~/ 4) - ((g2 + 99) ~/ 100) + ((g2 + 399) ~/ 400) + gd + m[gm - 1];
  int jy = -1595 + (33 * (d ~/ 12053)); d %= 12053;
  jy += 4 * (d ~/ 1461); d %= 1461;
  if (d > 365) { jy += (d - 1) ~/ 365; d = (d - 1) % 365; }
  return [jy, (d < 186) ? 1 + (d ~/ 31) : 7 + ((d - 186) ~/ 30), 1 + ((d < 186) ? (d % 31) : ((d - 186) % 30))];
}
int? bmCalculateAgeFromBirthDate(String raw) {
  String s = raw;
  const fa = ['۰','۱','۲','۳','۴','۵','۶','۷','۸','۹'], ar = ['٠','١','٢','٣','٤','٥','٦','٧','٨','٩'];
  for (int i = 0; i < 10; i++) { s = s.replaceAll(fa[i], '$i').replaceAll(ar[i], '$i'); }
  final p = RegExp(r'\d+').allMatches(s).map((m) => int.tryParse(m.group(0)!) ?? 0).where((n) => n > 0).toList();
  if (p.isEmpty) return null;
  final now = DateTime.now(); final jn = _bmG2J(now.year, now.month, now.day);
  final int cy = jn[0], cm = jn[1], cd = jn[2];
  if (p.length == 1) return (p[0] >= 1300 && p[0] <= cy) ? (cy - p[0]).clamp(8, 100) : (p[0] >= 8 && p[0] <= 100 ? p[0] : null);
  int by = 0, bm = 1, bd = 1;
  if (p.length >= 3) {
    if (p[2] >= 1300) { bd = p[0]; bm = p[1]; by = p[2]; }
    else if (p[0] >= 1300) { by = p[0]; bm = p[1]; bd = p[2]; }
    else if (p[2] >= 30 && p[2] <= 99) { bd = p[0]; bm = p[1]; by = 1300 + p[2]; }
  } else if (p.length == 2) {
    if (p[1] >= 1300) { bm = p[0]; by = p[1]; } else if (p[0] >= 1300) { by = p[0]; bm = p[1]; }
  }
  if (by < 1300 || by > cy) return null;
  int age = cy - by; if (cm < bm || (cm == bm && cd < bd)) age -= 1;
  return age.clamp(8, 100);
}
Future<T?> bmShowResponsiveSheet<T>({
  required BuildContext context, required WidgetBuilder builder,
  Color? backgroundColor, double? elevation, ShapeBorder? shape, Clip? clipBehavior,
  BoxConstraints? constraints, Color? barrierColor, bool isScrollControlled = true,
  bool useRootNavigator = false, bool isDismissible = true, bool enableDrag = true,
  bool? showDragHandle, bool useSafeArea = true, RouteSettings? routeSettings,
  AnimationController? transitionAnimationController, Offset? anchorPoint,
}) {
  final rmq = MediaQuery.of(context);
  double sb = rmq.viewPadding.bottom > rmq.padding.bottom ? rmq.viewPadding.bottom : rmq.padding.bottom;
  if (sb < 48.0) sb = 48.0;
  return showModalBottomSheet<T>(
    context: context, isScrollControlled: true, useSafeArea: true,
    backgroundColor: backgroundColor ?? bmCardColor, elevation: elevation,
    shape: shape ?? const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    clipBehavior: clipBehavior ?? Clip.antiAlias, barrierColor: barrierColor,
    useRootNavigator: useRootNavigator, isDismissible: isDismissible, enableDrag: enableDrag,
    showDragHandle: showDragHandle, routeSettings: routeSettings,
    transitionAnimationController: transitionAnimationController, anchorPoint: anchorPoint,
    constraints: constraints ?? BoxConstraints(maxHeight: rmq.size.height * 0.88, maxWidth: rmq.size.width > 560 ? 520 : rmq.size.width),
    builder: (ctx) {
      final mq = MediaQuery.of(ctx);
      final bp = (mq.viewPadding.bottom > sb ? mq.viewPadding.bottom : sb) + mq.viewInsets.bottom + 20.0;
      return SafeArea(top: false, bottom: true, child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: mq.size.height * 0.86),
        child: SingleChildScrollView(physics: const BouncingScrollPhysics(), padding: EdgeInsets.only(bottom: bp), child: builder(ctx)),
      ));
    },
  );
}
String _bmSavedBirthStr = '';


class BmExerciseOfflineManager {
  static bool _checkedCleanup = false;
  static bool showCleanedBanner = false;

  static int _iranTodayEpochDay() {
    final iran = DateTime.now().toUtc().add(const Duration(hours: 3, minutes: 30));
    return DateTime.utc(iran.year, iran.month, iran.day).millisecondsSinceEpoch ~/ 86400000;
  }

  static Future<void> checkAndCleanupOldCache() async {
    if (_checkedCleanup) return;
    _checkedCleanup = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedDay = prefs.getInt('bm_offline_ex_day_v2') ?? 0;
      final today = _iranTodayEpochDay();
      if (savedDay > 0 && (today - savedDay) >= 3) {
        await prefs.remove('bm_offline_ex_gif_cache_v2');
        await prefs.remove('bm_offline_ex_day_v2');
        showCleanedBanner = true;
      }
    } catch (_) {}
  }

  static Future<Uint8List?> getCachedGif(String exerciseName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('bm_offline_ex_gif_cache_v2');
      if (raw == null || raw.isEmpty) return null;
      final Map<String, dynamic> map = jsonDecode(raw);
      final entry = map[exerciseName];
      if (entry is String && entry.isNotEmpty) {
        return base64Decode(entry);
      }
    } catch (_) {}
    return null;
  }

  static Future<bool> isTodayDownloaded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedDay = prefs.getInt('bm_offline_ex_day_v2') ?? 0;
      return savedDay > 0 && (_iranTodayEpochDay() - savedDay) < 3;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> downloadAllForToday(List<String> names) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final Map<String, dynamic> cache = {};
      for (final name in names) {
        final rUri = Uri.parse(
          '${AppConfig.serverBaseUrl}/api/exercise-media/resolve?q=${Uri.encodeComponent(name)}',
        );
        final rRes = await http.get(rUri).timeout(const Duration(seconds: 10));
        if (rRes.statusCode == 200) {
          final data = jsonDecode(utf8.decode(rRes.bodyBytes));
          if (data['found'] == true && data['gifUrl'] != null) {
            final gRes = await http.get(Uri.parse(data['gifUrl'].toString())).timeout(const Duration(seconds: 12));
            if (gRes.statusCode == 200) {
              cache[name] = base64Encode(gRes.bodyBytes);
            }
          }
        }
      }
      if (cache.isNotEmpty) {
        await prefs.setString('bm_offline_ex_gif_cache_v2', jsonEncode(cache));
        await prefs.setInt('bm_offline_ex_day_v2', _iranTodayEpochDay());
        return true;
      }
    } catch (_) {}
    return false;
  }
}

class BmExerciseDemoBox extends StatefulWidget {
  final String exerciseName;
  final String muscleGroup;
  final List<String> allTodayNames;

  const BmExerciseDemoBox({
    super.key,
    required this.exerciseName,
    required this.muscleGroup,
    required this.allTodayNames,
  });

  @override
  State<BmExerciseDemoBox> createState() => _BmExerciseDemoBoxState();
}

class _BmExerciseDemoBoxState extends State<BmExerciseDemoBox> {
  Uint8List? _offlineGif;
  String? _onlineGifUrl;
  bool _loading = true;
  bool _notFound = false;
  bool _downloadingAll = false;
  bool _todaySaved = false;

  @override
  void initState() {
    super.initState();
    _initMedia();
  }

  @override
  void didUpdateWidget(covariant BmExerciseDemoBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exerciseName != widget.exerciseName) {
      _initMedia();
    }
  }

  Future<void> _initMedia() async {
    if (mounted) setState(() { _loading = true; _notFound = false; _offlineGif = null; _onlineGifUrl = null; });
    await BmExerciseOfflineManager.checkAndCleanupOldCache();
    if (BmExerciseOfflineManager.showCleanedBanner && mounted) {
      BmExerciseOfflineManager.showCleanedBanner = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              duration: Duration(seconds: 6),
              content: Text(
                'رفیق نگران نباش حافظه گوشیت پر نمیشه 😅 دیتای ۳ روز قبل پاک شد و الان می‌تونی دیتای جدید دانلود کنی 😉',
              ),
            ),
          );
        }
      });
    }

    final savedToday = await BmExerciseOfflineManager.isTodayDownloaded();
    final cached = await BmExerciseOfflineManager.getCachedGif(widget.exerciseName);
    if (cached != null) {
      if (mounted) {
        setState(() {
          _offlineGif = cached;
          _todaySaved = savedToday;
          _loading = false;
        });
      }
      return;
    }

    try {
      final uri = Uri.parse(
        '${AppConfig.serverBaseUrl}/api/exercise-media/resolve?q=${Uri.encodeComponent(widget.exerciseName)}&m=${Uri.encodeComponent(widget.muscleGroup)}',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        if (data['found'] == true && data['gifUrl'] != null && mounted) {
          setState(() {
            _onlineGifUrl = data['gifUrl'].toString();
            _todaySaved = savedToday;
            _loading = false;
          });
          return;
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _notFound = true;
        _todaySaved = savedToday;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(
        height: 90,
        width: double.infinity,
        decoration: BoxDecoration(
          color: bmSurfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: BMColors.neonCyan.withOpacity(0.3)),
        ),
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (_notFound || (_offlineGif == null && _onlineGifUrl == null)) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bmSurfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: BMColors.neonCyan.withOpacity(0.35)),
        ),
        child: Row(
          children: [
            const Text('🔍', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'برای این حرکت خاص انیمیشن موجود نیست، توی گوگل سرچ کن',
                style: TextStyle(
                  fontSize: 11.8,
                  fontWeight: FontWeight.w700,
                  color: bmTextSubColor,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          height: 185,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: BMColors.neonCyan.withOpacity(0.5), width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _offlineGif != null
                  ? Image.memory(_offlineGif!, fit: BoxFit.contain, gaplessPlayback: true)
                  : Image.network(
                      _onlineGifUrl!,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Text(
                          'برای این حرکت خاص انیمیشن موجود نیست، توی گوگل سرچ کن',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Colors.black87),
                        ),
                      ),
                    ),
              if (_offlineGif != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'آفلاین ⚡',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: BMColors.neonGreen),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: _todaySaved ? BMColors.neonGreen : BMColors.neonCyan.withOpacity(0.5)),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: (_downloadingAll || _todaySaved)
                ? null
                : () async {
                    setState(() => _downloadingAll = true);
                    final ok = await BmExerciseOfflineManager.downloadAllForToday(widget.allTodayNames);
                    if (mounted) {
                      setState(() {
                        _downloadingAll = false;
                        _todaySaved = ok;
                      });
                      if (ok) {
                        _initMedia();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(duration: const Duration(seconds: 10), content: Text('همه‌ی انیمیشن‌های امروز برای حالت آفلاین (تا ۳ روز) دانلود شد! ⚡📥')),
                        );
                      }
                    }
                  },
            icon: _downloadingAll
                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(_todaySaved ? Icons.offline_pin_rounded : Icons.download_for_offline_outlined, size: 18),
            label: Text(
              _downloadingAll
                  ? 'در حال دانلود انیمیشن‌های امروز...'
                  : (_todaySaved ? 'انیمیشن‌های امروز آفلاین ذخیره شد ✅ (پاکسازی خودکار بعد از ۳ روز)' : 'دانلود انیمیشن‌های امروز برای حالت آفلاین ⬇️'),
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class BmNativeBridge {
  static const MethodChannel _ch = MethodChannel('ir.matinmohammadi.bodymod/native');

  static Future<String> getHardwareDeviceId(SharedPreferences prefs) async {
    try {
      final String? aid = await _ch.invokeMethod<String>('getAndroidId');
      if (aid != null && aid.trim().isNotEmpty) {
        final full = 'aid_${aid.trim()}';
        await prefs.setString('bm_device_id_v1', full);
        return full;
      }
    } catch (_) {}
    var existing = prefs.getString('bm_device_id_v1') ?? '';
    if (existing.isEmpty) {
      existing = 'dev_${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecondsSinceEpoch % 999999}';
      await prefs.setString('bm_device_id_v1', existing);
    }
    return existing;
  }

  static Future<void> scheduleBlueHeartMorningReminder() async {
    try {
      final nowUtc = DateTime.now().toUtc();
      final iranNow = nowUtc.add(const Duration(hours: 3, minutes: 30));
      final nextMorningIran = DateTime.utc(iranNow.year, iranNow.month, iranNow.day + 1, 9, 0);
      final delayMs = nextMorningIran.difference(iranNow).inMilliseconds;
      await _ch.invokeMethod('scheduleStreakReminder', {
        'delayMillis': delayMs > 60000 ? delayMs : 43200000,
        'title': 'آتیش استریکت آبی شده! 💙🔥',
        'body': 'من چیزی نمیگم و نصیحتت نمیکنم 😂\nولی امروز تعامل نکردی، اگه ادامه بدی آتیش استریکت خاموش میشه و از صفر شروع میشه و زحماتت به باد میره',
      });
    } catch (_) {}
  }
}

class BmBirthDateThreeBoxes extends StatefulWidget {
  final TextEditingController controller;
  const BmBirthDateThreeBoxes({super.key, required this.controller});
  @override
  State<BmBirthDateThreeBoxes> createState() => _BmBirthDateThreeBoxesState();
}
class _BmBirthDateThreeBoxesState extends State<BmBirthDateThreeBoxes> {
  int? _day, _month, _year;
  static const List<String> _mNames = ['فروردین','اردیبهشت','خرداد','تیر','مرداد','شهریور','مهر','آبان','آذر','دی','بهمن','اسفند'];
  @override
  void initState() { super.initState(); _parseInitial(); }
  void _parseInitial() {
    String raw = widget.controller.text.trim();
    if (raw.isEmpty || !raw.contains('/')) raw = _bmSavedBirthStr;
    if (raw.contains('/')) {
      final p = raw.split('/').map((e) => int.tryParse(e.trim()) ?? 0).toList();
      if (p.length >= 3) {
        if (p[2] >= 1300) { _day = p[0]; _month = p[1]; _year = p[2]; }
        else if (p[0] >= 1300) { _year = p[0]; _month = p[1]; _day = p[2]; }
      }
    }
  }
  void _updateCtrl() {
    if (_day != null && _month != null && _year != null) {
      _bmSavedBirthStr = '$_day/$_month/$_year';
      widget.controller.text = _bmSavedBirthStr;
    }
    setState(() {});
  }
  Future<void> _pickNum(String title, int minV, int maxV, int? cur, ValueChanged<int> onPick, {bool isM = false, bool rev = false}) async {
    final items = <int>[];
    if (rev) { for (int i = maxV; i >= minV; i--) items.add(i); } else { for (int i = minV; i <= maxV; i++) items.add(i); }
    await bmShowResponsiveSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: bmTextColor)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: items.map((val) {
            final sel = val == cur;
            final lbl = isM ? '$val (${_mNames[val - 1]})' : '$val';
            return InkWell(
              onTap: () { onPick(val); Navigator.pop(ctx); },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: isM ? 12 : 14, vertical: 9),
                decoration: BoxDecoration(color: sel ? const Color(0xFF00E5A3) : bmSurfaceColor, borderRadius: BorderRadius.circular(10), border: Border.all(color: sel ? const Color(0xFF00E5A3) : bmBorderColor)),
                child: Text(lbl, style: TextStyle(color: sel ? Colors.black : bmTextColor, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            );
          }).toList()),
        ]),
      ),
    );
  }
  Widget _box(String lbl, String? val, VoidCallback onTap) {
    final ok = val != null && val.isNotEmpty;
    return Expanded(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(12), child: Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
      decoration: BoxDecoration(color: bmCardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: ok ? const Color(0xFF00E5A3).withOpacity(0.75) : bmBorderColor)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(lbl, style: TextStyle(fontSize: 10, color: bmTextMutedColor)),
        const SizedBox(height: 2),
        Text(ok ? val : 'انتخاب', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: ok ? bmTextColor : bmTextMutedColor)),
      ]),
    )));
  }
  @override
  Widget build(BuildContext context) {
    final age = (_day != null && _month != null && _year != null) ? bmCalculateAgeFromBirthDate('$_day/$_month/$_year') : null;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Padding(padding: const EdgeInsets.only(bottom: 5, right: 2), child: Text(age != null ? 'تاریخ تولد (سن: $age سال 🎂)' : 'تاریخ تولد (کادر روز / ماه / سال)', style: TextStyle(fontSize: 11, color: bmTextSubColor))),
      Row(children: [
        _box('روز', _day?.toString(), () => _pickNum('انتخاب روز تولد', 1, 31, _day, (v) { _day = v; _updateCtrl(); })),
        const SizedBox(width: 5),
        _box('ماه', _month?.toString(), () => _pickNum('انتخاب ماه تولد', 1, 12, _month, (v) { _month = v; _updateCtrl(); }, isM: true)),
        const SizedBox(width: 5),
        _box('سال', _year?.toString(), () => _pickNum('انتخاب سال تولد (شمسی)', 1325, 1396, _year, (v) { _year = v; _updateCtrl(); }, rev: true)),
      ]),
    ]);
  }
}
// --- [BODYMOD SMART WORKOUT, HIDDEN NEAT/TDEE & SURPLUS AI ENGINE] ---
String bmGlobalEquipment = 'در خانه بدون تجهیزات (وزن بدن)';
String bmGlobalGoal = 'افزایش وزن و عضله سازی';
double bmGlobalWeight = 60.0;
double bmGlobalHeight = 175.0;
int bmGlobalAge = 21;
int bmGlobalDaysPerWeek = 3;
int bmWorkoutBurnKcal = 0;
String bmAiSurplusSnack = '';
List<Map<String, String>> bmAiCustomWorkouts = [];
List<String> bmGlobalTargetMuscles = ['کل بدن'];
const List<String> bmTargetMuscleOptions = ['کل بدن', 'سینه', 'شکم', 'بازو', 'پشت و سرشانه', 'ران و باسن'];
const List<String> bmWorkoutWeekDays = ['شنبه', 'یکشنبه', 'دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه'];
Map<String, Map<String, dynamic>> bmAiWeeklyWorkouts = {};
int bmSelectedWorkoutDayIdx = 0;
bool bmIsGeneratingWorkout = false;

// محاسبه مخفی در پس‌زمینه: متابولیسم پایه + کارهای عادی روزانه (راه رفتن، صحبت کردن و...) + ضریب تمرین هفتگی
int _bmComputeHiddenDailyBurn() {
  final double bmr = (10 * bmGlobalWeight) + (6.25 * bmGlobalHeight) - (5 * bmGlobalAge) + 5;
  // ضریب تحرک پایه و کارهای روزمره (راه رفتن، صحبت کردن، فعالیت‌های عادی) + روزهای تمرین در هفته
  final double neatAndActivityFactor = 1.25 + (bmGlobalDaysPerWeek.clamp(1, 7) * 0.055);
  return (bmr * neatAndActivityFactor).round();
}

// محاسبه کالری مصرفی جلسه تمرین در باشگاه زنده (تنها عددی که در باشگاه زنده نمایش داده می‌شود)
int bmGetVisibleWorkoutCalories() {
  if (bmWorkoutBurnKcal > 50) return bmWorkoutBurnKcal;
  final bool isBw = bmGlobalEquipment.contains('بدون تجهیزات') || bmGlobalEquipment.contains('وزن بدن');
  final double met = isBw ? 5.2 : 6.2;
  // حدود ۴۵ دقیقه تمرین مفید بر اساس وزن کاربر
  return ((met * 3.5 * bmGlobalWeight / 200.0) * 45.0).round().clamp(160, 550);
}

// پیشنهاد هوشمند خوراکی و میان‌وعده برای ایجاد «کالری مازاد» (بیشتر از کالری سوخته شده)
String bmGetSurplusRecommendation() {
  final int wBurn = bmGetVisibleWorkoutCalories();
  final int hiddenTotal = _bmComputeHiddenDailyBurn() + wBurn;
  final bool isGain = bmGlobalGoal.contains('افزایش') || bmGlobalGoal.contains('عضله') || bmGlobalGoal.contains('حجم');
  if (bmAiSurplusSnack.trim().isNotEmpty) return bmAiSurplusSnack.trim();
  if (isGain) {
    final int surplusSnackKcal = wBurn + 260;
    final int dailyTargetWithSurplus = hiddenTotal + 450;
    return 'برای جبران این $wBurn کالریِ تمرین (و کالری کارهای عادی روزانه که مربی توی دلش حساب کرده 😉) و رفتن به فاز «کالری مازاد»، پیشنهاد مربی بعد از تمرین یک میان‌وعده حدود $surplusSnackKcal کالری (مثل شیک شیر و موز و کره بادام‌زمینی یا شیره انگور و گردو + تخم‌مرغ) هست تا مجموع دریافتی روزانه‌ات از $dailyTargetWithSurplus کالری رد بشه و عضله بسازی! 🍌🥜💪';
  }
  return 'در این جلسه حدود $wBurn کالری می‌سوزونی! بعد از تمرین برای ریکاوری عضلات یک میان‌وعده پروتئینی سبک (مثل سفیده تخم‌مرغ، سینه مرغ یا ماست ایسلندی) به همراه آب کافی نوش جان کن! 🥚💧';
}

Future<void> bmLoadSavedAiWorkouts() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    for (final k in prefs.getKeys()) {
      final v = prefs.get(k);
      final kl = k.toLowerCase();
      if (v is String) {
        if (v.contains('بدون تجهیزات') || v.contains('وزن بدن') || v.contains('باشگاه') || v.contains('دمبل')) bmGlobalEquipment = v;
        if (v.contains('عضله') || v.contains('چربی') || v.contains('کاهش وزن') || v.contains('تناسب') || v.contains('افزایش وزن')) bmGlobalGoal = v;
        if (v.contains('روز در هفته')) {
          final dm = RegExp(r'\d+').firstMatch(v.replaceAll('۱','1').replaceAll('۲','2').replaceAll('۳','3').replaceAll('۴','4').replaceAll('۵','5').replaceAll('۶','6').replaceAll('۷','7'));
          if (dm != null) bmGlobalDaysPerWeek = int.tryParse(dm.group(0)!) ?? 3;
        }
      } else if (v is double || v is int) {
        final double dv = (v as num).toDouble();
        if (kl.contains('weight') && !kl.contains('target') && dv >= 30 && dv <= 200) bmGlobalWeight = dv;
        if (kl.contains('height') && dv >= 120 && dv <= 230) bmGlobalHeight = dv;
        if (kl.contains('age') && dv >= 10 && dv <= 95) bmGlobalAge = dv.round();
      }
    }
    bmWorkoutBurnKcal = prefs.getInt('bm_ai_workout_burn_kcal') ?? 0;
    bmAiSurplusSnack = prefs.getString('bm_ai_surplus_snack') ?? '';
    bmWorkoutQuotaWeekUsedGlobal = prefs.getString('bm_workout_quota_week_v1') ?? '';
    final savedMuscles = prefs.getStringList('bm_target_muscles_v1');
    if (savedMuscles != null && savedMuscles.isNotEmpty) {
      bmGlobalTargetMuscles = List<String>.from(savedMuscles);
    }
    final savedWeeklyJson = prefs.getString('bm_ai_weekly_workouts_v1');
    if (savedWeeklyJson != null && savedWeeklyJson.isNotEmpty) {
      final Map<String, dynamic> wDecoded = jsonDecode(savedWeeklyJson);
      bmAiWeeklyWorkouts = wDecoded.map((k, v) => MapEntry(k.toString(), Map<String, dynamic>.from(v as Map)));
      for (int i = 0; i < bmWorkoutWeekDays.length; i++) {
        final dObj = bmAiWeeklyWorkouts[bmWorkoutWeekDays[i]];
        if (dObj != null && dObj['is_rest'] != true && dObj['exercises'] is List && (dObj['exercises'] as List).isNotEmpty) {
          bmSelectedWorkoutDayIdx = i;
          bmAiCustomWorkouts = (dObj['exercises'] as List).map((e) => Map<String, String>.from((e as Map).map((k, v) => MapEntry(k.toString(), v.toString())))).toList();
          break;
        }
      }
    }
    final savedJson = prefs.getString('bm_ai_custom_workouts_v1');
    if (bmAiCustomWorkouts.isEmpty && savedJson != null && savedJson.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(savedJson);
      bmAiCustomWorkouts = decoded.map((e) => Map<String, String>.from((e as Map).map((k, v) => MapEntry(k.toString(), v.toString())))).toList();
    }
  } catch (_) {}
}

String bmExStr(int idx, String role, String orig) {
  if (idx >= 0 && idx < bmAiCustomWorkouts.length) {
    final ai = bmAiCustomWorkouts[idx];
    final v = ai[role];
    if (v != null && v.trim().isNotEmpty) return v.trim();
  }
  final eq = bmGlobalEquipment;
  final bool isBw = eq.contains('بدون تجهیزات') || eq.contains('وزن بدن') || (!eq.contains('دمبل') && !eq.contains('باشگاه'));
  if (!isBw) return orig;
  String out = orig;
  if (out.contains('پرس سینه یا سرشانه با دمبل')) return 'شنا سوئدی استاندارد و دست‌باز با وزن بدن (کنترل ۳ ثانیه‌ای)';
  if (out.contains('زیربغل') && (out.contains('دمبل') || out.contains('هالتر') || out.contains('سیم'))) return 'حرکت سوپرمن و کشش معکوس کتف روی زمین (وزن بدن)';
  if (out.contains('اسکات') && (out.contains('دمبل') || out.contains('هالتر') || out.contains('وزنه'))) return 'اسکات عمیق و لانج متناوب با وزن بدن (کنترل ۳ ثانیه‌ای)';
  if ((out.contains('جلوبازو') || out.contains('پشت‌بازو') || out.contains('پشت بازو') || out.contains('بازو')) && out.contains('دمبل')) return 'دیپ پشت‌بازو روی لبه صندلی و شنا الماسی (وزن بدن)';
  if (out.contains('سرشانه') && out.contains('دمبل')) return 'شنا پایک (Pike Push-up) مخصوص سرشانه با وزن بدن';
  out = out.replaceAll('پایین آوردن وزنه', 'پایین بردن کنترل‌شده بدن');
  out = out.replaceAll('پرس به بالا', 'فشار قدرتی با وزن بدن به بالا');
  out = out.replaceAll('با دمبل یا هالتر', 'با وزن بدن');
  out = out.replaceAll('با دمبل', 'با وزن بدن');
  out = out.replaceAll('دمبل‌ها', 'دست‌ها');
  out = out.replaceAll('دمبل', 'وزن بدن');
  out = out.replaceAll('وزنه', 'وزن بدن');
  return out;
}

Future<bool> bmGenerateAiWorkoutPlan(BuildContext context, {VoidCallback? onDone, Map<String, String>? authHeaders}) async {
  if (bmIsGeneratingWorkout) return false;
  if (!bmTryAcquireAiCooldown(context)) return false;
  bmIsGeneratingWorkout = true;
  if (onDone != null) onDone();
  try {
    final prefs = await SharedPreferences.getInstance();
    await bmLoadSavedAiWorkouts();
    final eq = bmGlobalEquipment;
    final gl = bmGlobalGoal;
    final int hiddenRoutineKcal = _bmComputeHiddenDailyBurn();
    final int estWorkoutKcal = bmGetVisibleWorkoutCalories();
    final bool isBw = eq.contains('بدون تجهیزات') || eq.contains('وزن بدن');
    final eqRule = isBw
        ? 'کاربر هیچ وسیله‌ای ندارد (فقط وزن بدن در خانه). اکیداً هیچ حرکتی با دمبل، هالتر، وزنه یا دستگاه نده! تمام ۷ حرکت باید ۱۰۰٪ با وزن بدن باشند.'
        : 'تجهیزات کاربر: ' + eq + '. تمام حرکات را دقیقاً متناسب با همین تجهیزات طراحی کن.';
    final prevTitles = bmAiCustomWorkouts.map((e) => e['title'] ?? '').where((t) => t.isNotEmpty).join('، ');
    final varietyRule = prevTitles.isNotEmpty
        ? ' تمرین‌های قبلی کاربر این‌ها بوده (تکرارشون نکن و حرکات کاملاً جدید، متنوع و خلاقانه بده): ' + prevTitles + '. '
        : ' حرکات باید کاملاً متنوع، علمی، جذاب و غیرتکراری باشن و کل زوایای عضلات هدف رو پوشش بدن. ';
    final musclesStr = bmGlobalTargetMuscles.isEmpty ? 'کل بدن' : bmGlobalTargetMuscles.join('، ');
    final splitRule = bmGlobalDaysPerWeek <= 2
        ? 'چون کاربر فقط ' + bmGlobalDaysPerWeek.toString() + ' روز در هفته تمرین می‌کنه، در روزهای تمرینی برنامه کل بدن (Full Body) بده و بقیه روزهای هفته رو is_rest: true بذار.'
        : 'چون کاربر ' + bmGlobalDaysPerWeek.toString() + ' روز در هفته تمرین می‌کنه، برنامه ۷ روزه علمی با تفکیک عضلات مرتبط بچین (مثلاً بالاتنه/پایین‌تنه یا Push/Pull/Legs) طوری که عضله‌ای که دیروز تمرین کرده، فرداش حتماً استراحت کنه و دو روز پشت سر هم یک عضله تمرین داده نشه! دقیقاً ' + bmGlobalDaysPerWeek.toString() + ' روز تمرینی (is_rest: false) و بقیه روزها استراحت (is_rest: true) باشه.';
    final prompt = 'تو مربی حرفه‌ای بادی‌مود هستی. مشخصات کاربر: وزن ' + bmGlobalWeight.round().toString() + ' کیلو، قد ' + bmGlobalHeight.round().toString() + '، سن ' + bmGlobalAge.toString() + '، تمرین در هفته: ' + bmGlobalDaysPerWeek.toString() + ' روز، هدف: ' + gl + '، عضلات و نواحی هدف کاربر: ' + musclesStr + '.' + varietyRule
        + 'قانون علمی تقسیم روزهای هفته: ' + splitRule + ' '
        + 'محاسبه مخفی پس‌زمینه (فقط برای اطلاع خودت جهت ایجاد تعادل کالری؛ این عدد روزمره را به کاربر نگو): کالری کارهای عادی روزانه مثل راه رفتن و صحبت کردن و تحرک هفتگی = ' + hiddenRoutineKcal.toString() + ' کالری. '
        + 'قانون تجهیزات: ' + eqRule + ' '
        + 'فقط و فقط یک آبجکت JSON خالص با این ۳ کلید برگردان: '
        + '{"workout_calories": ' + estWorkoutKcal.toString() + ', "surplus_snack": "پیشنهاد دقیق خوراکی و میان‌وعده برای ایجاد کالری مازاد یا ریکاوری", "weekly_plan": {"شنبه": {"is_rest": false, "focus": "عنوان عضله هدف این روز", "exercises": [۷ آبجکت حرکت به ترتیب گرم کردن، ست اصلی، سرد کردن با کلیدهای title و muscle و breath و tip]}, "یکشنبه": ..., "دوشنبه": ..., "سه‌شنبه": ..., "چهارشنبه": ..., "پنجشنبه": ..., "جمعه": ...}} (برای روزهای استراحت is_rest را true و exercises را [] بگذار).';
    final reqHeaders = <String, String>{'Content-Type': 'application/json'};
    if (authHeaders != null) reqHeaders.addAll(authHeaders);
    final res = await http.post(
      Uri.parse('${AppConfig.serverBaseUrl}/api/ai/workout-plan'),
      headers: reqHeaders,
      body: jsonEncode({'message': prompt, 'prompt': prompt, 'mode': 'workout_plan', 'model': 'gemini-3.5-flash-lite'}),
    ).timeout(const Duration(seconds: 45));
    if (res.statusCode != 200) {
      String errMsg = 'خطا در ساخت برنامه ورزشی! مطمئن شو وارد شدی و اشتراکت فعاله 🔒';
      try {
        final errData = jsonDecode(utf8.decode(res.bodyBytes));
        if (errData is Map && (errData['message'] != null || errData['error'] != null)) {
          errMsg = (errData['message'] ?? errData['error']).toString();
        }
      } catch (_) {}
      bmIsGeneratingWorkout = false;
      if (onDone != null) onDone();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration: const Duration(seconds: 10), content: Text(errMsg)));
      }
      return false;
    }
    bmMaybeShowRatingPopup();
    String rawReply = res.body;
    try {
      final d = jsonDecode(res.body);
      rawReply = (d['reply'] ?? d['response'] ?? d['text'] ?? d['message'] ?? res.body).toString();
    } catch (_) {}
    final objS = rawReply.indexOf('{');
    final objE = rawReply.lastIndexOf('}');
    if (objS != -1 && objE != -1 && objE > objS) {
      final dynamic parsed = jsonDecode(rawReply.substring(objS, objE + 1));
      if (parsed is Map) {
        if (parsed['workout_calories'] != null) {
          bmWorkoutBurnKcal = int.tryParse(parsed['workout_calories'].toString()) ?? estWorkoutKcal;
          await prefs.setInt('bm_ai_workout_burn_kcal', bmWorkoutBurnKcal);
        }
        if (parsed['surplus_snack'] != null && parsed['surplus_snack'].toString().trim().isNotEmpty) {
          bmAiSurplusSnack = parsed['surplus_snack'].toString().trim();
          await prefs.setString('bm_ai_surplus_snack', bmAiSurplusSnack);
        }
        bool savedAnyWorkout = false;
        if (parsed['weekly_plan'] is Map && (parsed['weekly_plan'] as Map).isNotEmpty) {
          final Map<String, dynamic> wp = Map<String, dynamic>.from(parsed['weekly_plan'] as Map);
          bmAiWeeklyWorkouts = {};
          for (final d in bmWorkoutWeekDays) {
            if (wp[d] is Map) {
              bmAiWeeklyWorkouts[d] = Map<String, dynamic>.from(wp[d] as Map);
            }
          }
          if (bmAiWeeklyWorkouts.isNotEmpty) {
            await prefs.setString('bm_ai_weekly_workouts_v1', jsonEncode(bmAiWeeklyWorkouts));
            for (int i = 0; i < bmWorkoutWeekDays.length; i++) {
              final dObj = bmAiWeeklyWorkouts[bmWorkoutWeekDays[i]];
              if (dObj != null && dObj['is_rest'] != true && dObj['exercises'] is List && (dObj['exercises'] as List).isNotEmpty) {
                bmSelectedWorkoutDayIdx = i;
                bmAiCustomWorkouts = (dObj['exercises'] as List).map((e) => Map<String, String>.from((e as Map).map((k, v) => MapEntry(k.toString(), v.toString())))).toList();
                await prefs.setString('bm_ai_custom_workouts_v1', jsonEncode(bmAiCustomWorkouts));
                break;
              }
            }
            savedAnyWorkout = true;
          }
        }
        if (!savedAnyWorkout && parsed['exercises'] is List && (parsed['exercises'] as List).isNotEmpty) {
          final List<dynamic> arr = parsed['exercises'];
          bmAiCustomWorkouts = arr.map((e) => Map<String, String>.from((e as Map).map((k, v) => MapEntry(k.toString(), v.toString())))).toList();
          await prefs.setString('bm_ai_custom_workouts_v1', jsonEncode(bmAiCustomWorkouts));
          savedAnyWorkout = true;
        }
        if (savedAnyWorkout) {
          bmWorkoutQuotaWeekUsedGlobal = bmCurrentIranWeekKey();
          bmRemainingWorkoutQuotaGlobal = 0;
          await prefs.setString('bm_workout_quota_week_v1', bmWorkoutQuotaWeekUsedGlobal);
          bmIsGeneratingWorkout = false;
          if (onDone != null) onDone();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(duration: const Duration(seconds: 10), content: Text('✅ برنامه تمرینی ۷ روزه علمی، کالری‌سوزی و میان‌وعده توسط هوش مصنوعی تنظیم شد! 💪🔥'), backgroundColor: Color(0xFF00C896)));
          }
          return true;
        }
      }
    }
  } catch (_) {}
  bmIsGeneratingWorkout = false;
  if (onDone != null) onDone();
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(duration: const Duration(seconds: 10), content: Text('⚠️ رفیق الان ترافیک سرورهای هوش مصنوعی خیلی بالاست! 😅 مشکل از برنامه ما نیست و سهمیه‌ات هم اصلاً کم نشده؛ چند دقیقه دیگه دوباره امتحان کن تا جوابت رو بدم! ❤️🙏'), backgroundColor: Colors.redAccent));
  }
  return false;
}
// --- [END SMART WORKOUT ENGINE] ---
// --- [BODYMOD HIGH-CONTRAST DARK & LIGHT THEME ENGINE] ---
bool bmIsDarkTheme = true;
Color get bmBgColor => bmIsDarkTheme ? const Color(0xFF0B0F17) : const Color(0xFFF1F5F9);
Color get bmCardColor => bmIsDarkTheme ? const Color(0xFF151B26) : const Color(0xFFFFFFFF);
Color get bmSurfaceColor => bmIsDarkTheme ? const Color(0xFF1E2638) : const Color(0xFFE2E8F0);
Color get bmTextColor => bmIsDarkTheme ? const Color(0xFFFFFFFF) : const Color(0xFF0F172A);
Color get bmTextSubColor => bmIsDarkTheme ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B);
Color get bmTextMutedColor => bmIsDarkTheme ? const Color(0xFFCBD5E1) : const Color(0xFF334155);
Color get bmBorderColor => bmIsDarkTheme ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
Color get bmAccentColor => bmIsDarkTheme ? const Color(0xFF00E5A3) : const Color(0xFF059669);
Color get bmOnAccentColor => bmIsDarkTheme ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
Color get bmYellowBoxColor => const Color(0xFFFBBF24);
Color get bmOnYellowBoxColor => const Color(0xFF0F172A);
// --- [END THEME ENGINE] ---
// --- [BODYMOD LIVE 1000-USER BETA, REFERRAL, 1-DAY WELCOME VIP & FORCE UPDATE ENGINE] ---
const int bmCurrentAppVersion = 1;
int bmBetaCap = 1000;
int bmBetaSold = 1;
int bmBetaRemaining = 999;
bool bmBetaIsFull = false;
bool bmForceUpdateRequired = false;
String bmForceUpdateTitle = 'آپدیت حیاتی بادی‌مود منتشر شد! 🚀🔥';
String bmForceUpdateMsg = 'رفیق این نسخه از برنامه قدیمی شده! برای ادامه استفاده از مربی هوشمند، همین الان نسخه جدید رو از کافه‌بازار یا مایکت دریافت کن! 💪✨';
String bmUserPhoneGlobal = '';
int bmRefInvitedCount = 0;
int bmRefBonusDays = 0;
int bmRefActiveDaysLeft = 0;
String bmAppliedRefCode = '';
int bmDiscountPercent = 0;
int bmFinalSubPrice = 499000;
final TextEditingController bmRefInputCtrl = TextEditingController();
bool bmRefSubmitting = false;

String bmAccountIdGlobal = '';
bool bmIsAdminGlobal = false;
int bmRemainingWorkoutQuotaGlobal = 1;
String bmWorkoutQuotaWeekUsedGlobal = '';

String bmCurrentIranWeekKey() {
  final now = DateTime.now().toUtc().add(const Duration(hours: 3, minutes: 30));
  final start = DateTime.utc(now.year, 1, 1);
  final days = now.difference(start).inDays;
  final week = ((days + 1) / 7).ceil();
  return '${now.year}-W${week.toString().padLeft(2, '0')}';
}

bool bmIsWorkoutQuotaExhausted() {
  if (bmIsAdminGlobal) return false;
  if (bmRemainingWorkoutQuotaGlobal <= 0) return true;
  if (bmWorkoutQuotaWeekUsedGlobal == bmCurrentIranWeekKey()) return true;
  return false;
}

String bmGetMyReferralCode() {
  if (RegExp(r'^BM-\d{11}$').hasMatch(bmAccountIdGlobal)) {
    return bmAccountIdGlobal;
  }
  final seed = bmUserPhoneGlobal.trim();
  if (seed.isEmpty) return 'BM-10000000001';
  int h1 = 2166136261;
  int h2 = 16777619;
  for (int i = 0; i < seed.length; i++) {
    h1 = ((h1 ^ seed.codeUnitAt(i)) * 16777619) & 0x7fffffff;
    h2 = ((h2 + seed.codeUnitAt(i) * (i + 7)) * 31) & 0x7fffffff;
  }
  final p1 = (1 + (h1 % 9)).toString();
  final p2 = (h1 % 100000).toString().padLeft(5, '0');
  final p3 = (h2 % 100000).toString().padLeft(5, '0');
  return 'BM-$p1$p2$p3';
}

void bmShowForceUpdateModalIfNeeded(BuildContext context) {
  if (!bmForceUpdateRequired || !context.mounted) return;
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: bmCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFFFBBF24), width: 2)),
        title: Text(bmForceUpdateTitle, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: bmTextColor)),
        content: Text(bmForceUpdateMsg, style: TextStyle(fontSize: 13.5, color: bmTextSubColor, height: 1.5)),
        actions: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E5A3), foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () => BmStoreBilling.openStoreUpdate(),
            icon: const Icon(Icons.system_update_rounded, color: Colors.black),
            label: const Text('دریافت نسخه جدید از مارکت 🚀', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
          ),
        ],
      ),
    ),
  );
}

String bmDeviceIdGlobal = '';
bool bmStoreLockDialogShown = false;
bool bmAccountLimitDialogShown = false;

Future<String> bmGetOrCreateDeviceId() async {
  if (bmDeviceIdGlobal.isNotEmpty) return bmDeviceIdGlobal;
  final prefs = await SharedPreferences.getInstance();
  var id = await BmNativeBridge.getHardwareDeviceId(prefs);
  if (id.isEmpty) {
    final now = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final rnd = (now.hashCode ^ 0x5A7C9E).abs().toRadixString(36);
    id = 'BMDEV-$now-$rnd';
    await prefs.setString('bm_device_id_v1', id);
  }
  bmDeviceIdGlobal = id;
  return id;
}

Future<void> bmVerifyStoreIntegrity(BuildContext context) async {
  if (bmStoreLockDialogShown) return;
  try {
    final devId = await bmGetOrCreateDeviceId();
    final res = await http.post(
      Uri.parse('https://server.matin-mohammadi.ir/api/security/verify-store'),
      headers: {'Content-Type': 'application/json', 'X-Device-ID': devId},
      body: jsonEncode({
        'storeFlavor': BmStoreBilling.storeFlavor,
        'rsaKey': BmStoreBilling.rsaKey,
      }),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) {
      final d = jsonDecode(utf8.decode(res.bodyBytes));
      if (d is Map && d['valid'] == false && context.mounted && !bmStoreLockDialogShown) {
        bmStoreLockDialogShown = true;
        final String bazaarLink = (d['bazaarUrl'] ?? '').toString().trim().isNotEmpty
            ? d['bazaarUrl'].toString().trim()
            : 'https://cafebazaar.ir/app/ir.matinmohammadi.bodymod';
        final String myketLink = (d['myketUrl'] ?? '').toString().trim().isNotEmpty
            ? d['myketUrl'].toString().trim()
            : 'https://myket.ir/app/ir.matinmohammadi.bodymod';
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => PopScope(
            canPop: false,
            child: AlertDialog(
              backgroundColor: const Color(0xFF0E141B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.redAccent, width: 2),
              ),
              title: const Text(
                '🚨 نسخه غیررسمی شناسایی شد!',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w900, color: Colors.redAccent),
              ),
              content: const Text(
                'فکر کردی میتونی سر من کلاه بزاری؟ 🤣\nمن از تو هم زرنگترم 😂\nزود تند سریع برنامه رو پاک کن و از این لینک ها وارد فروشگاه های رسمی بازار یا مایکت شو و برنامه رسمی رو نصب کن 😉',
                textAlign: TextAlign.center,
                style: TextStyle(height: 1.7, fontSize: 14, color: Colors.white),
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => launchUrl(
                        Uri.parse(bazaarLink),
                        mode: LaunchMode.externalApplication,
                      ),
                      icon: const Icon(Icons.store_rounded),
                      label: const Text('دانلود رسمی از کافه‌بازار', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF38BDF8),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => launchUrl(
                        Uri.parse(myketLink),
                        mode: LaunchMode.externalApplication,
                      ),
                      icon: const Icon(Icons.shop_rounded),
                      label: const Text('دانلود رسمی از مایکت', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }
    }
  } catch (_) {}
}

Future<void> bmCheckDeviceAccountLimit(BuildContext context, String identifier) async {
  final cleanId = identifier.trim();
  if (cleanId.isEmpty || cleanId == 'anonymous' || bmAccountLimitDialogShown) return;
  try {
    final devId = await bmGetOrCreateDeviceId();
    final authType = cleanId.contains('@') ? 'google' : 'phone';
    final res = await http.post(
      Uri.parse('https://server.matin-mohammadi.ir/api/security/check-device-account'),
      headers: {'Content-Type': 'application/json', 'X-Device-ID': devId},
      body: jsonEncode({
        'deviceId': devId,
        'authType': authType,
        'identifier': cleanId,
      }),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 403 && context.mounted && !bmAccountLimitDialogShown) {
      final d = jsonDecode(utf8.decode(res.bodyBytes));
      if (d is Map && d['deviceAccountLimit'] == true) {
        bmAccountLimitDialogShown = true;
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => PopScope(
            canPop: false,
            child: AlertDialog(
              backgroundColor: const Color(0xFF0E141B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.amber, width: 1.8),
              ),
              title: const Text(
                '🕵️‍♂️ محدودیت ساخت اکانت!',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w900, color: Colors.amber),
              ),
              content: const Text(
                'نمیتونی سر من کلاه بزاری 😂\nفقط دوتا اکانت میتونی بسازی، یکی با شماره موبایل، یکی با اکانت گوگلت\nدکمه برگشت رو بزن و برگرد',
                textAlign: TextAlign.center,
                style: TextStyle(height: 1.7, fontSize: 14, color: Colors.white),
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      bmAccountLimitDialogShown = false;
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('برگشت', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
  } catch (_) {}
}

Future<void> bmShowChangeContactDialog(BuildContext context) async {
  String selectedType = 'phone';
  final inputCtrl = TextEditingController();
  bool submitting = false;
  String? statusError;

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDlgState) => AlertDialog(
        backgroundColor: const Color(0xFF0E141B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF10B981), width: 1.5),
        ),
        title: const Text(
          '✏️ تغییر شماره موبایل یا جیمیل',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF10B981), fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'بعد از تکمیل فرم مشخصات، می‌تونی شماره موبایل یا جیمیل اکانتت رو اینجا تغییر بدی و روی کلودفلر آپدیت کنی:',
              style: TextStyle(fontSize: 12.5, color: Colors.white70, height: 1.5),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('📱 شماره موبایل'),
                    selected: selectedType == 'phone',
                    onSelected: (_) => setDlgState(() {
                      selectedType = 'phone';
                      statusError = null;
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('📧 جیمیل'),
                    selected: selectedType == 'email',
                    onSelected: (_) => setDlgState(() {
                      selectedType = 'email';
                      statusError = null;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: inputCtrl,
              keyboardType: selectedType == 'phone' ? TextInputType.phone : TextInputType.emailAddress,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: selectedType == 'phone' ? 'مثلاً: 09141234567' : 'مثلاً: name@gmail.com',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: const Color(0xFF16202A),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            if (statusError != null) ...[
              const SizedBox(height: 8),
              Text(statusError!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: submitting ? null : () => Navigator.pop(ctx),
            child: const Text('انصراف', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.black,
            ),
            onPressed: submitting
                ? null
                : () async {
                    final val = inputCtrl.text.trim();
                    if (selectedType == 'phone' && val.length < 10) {
                      setDlgState(() => statusError = 'شماره موبایل معتبر نیست!');
                      return;
                    }
                    if (selectedType == 'email' && !val.contains('@')) {
                      setDlgState(() => statusError = 'آدرس جیمیل معتبر نیست!');
                      return;
                    }
                    setDlgState(() {
                      submitting = true;
                      statusError = null;
                    });
                    try {
                      final devId = await bmGetOrCreateDeviceId();
                      final prefs = await SharedPreferences.getInstance();
                      final token = prefs.getString('bm_auth_token') ?? prefs.getString('auth_token') ?? '';
                      final res = await http.post(
                        Uri.parse('https://server.matin-mohammadi.ir/api/account/update-contact'),
                        headers: {
                          'Content-Type': 'application/json',
                          'X-Device-ID': devId,
                          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
                        },
                        body: jsonEncode({
                          'deviceId': devId,
                          'currentIdentifier': bmUserPhoneGlobal,
                          'contactType': selectedType,
                          'newValue': val,
                        }),
                      ).timeout(const Duration(seconds: 12));
                      final d = jsonDecode(utf8.decode(res.bodyBytes));
                      if (res.statusCode == 200 && d is Map && d['ok'] == true) {
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(duration: const Duration(seconds: 10), content: Text((d['message'] ?? 'با موفقیت ذخیره شد ✅').toString())),
                          );
                        }
                      } else {
                        setDlgState(() {
                          submitting = false;
                          statusError = (d is Map ? (d['error'] ?? 'خطا در ثبت تغییرات') : 'خطا در ثبت تغییرات').toString();
                        });
                      }
                    } catch (_) {
                      setDlgState(() {
                        submitting = false;
                        statusError = 'خطا در اتصال به سرور کلودفلر! اینترنتت رو چک کن 🌐';
                      });
                    }
                  },
            child: Text(submitting ? 'در حال ثبت...' : 'ذخیره تغییرات ✅', style: const TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    ),
  );
}

Future<void> bmSyncBetaCountdown({BuildContext? context, VoidCallback? onUpdated}) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    bmBetaSold = prefs.getInt('bm_beta_sold_v1') ?? bmBetaSold;
    bmBetaRemaining = (bmBetaCap - bmBetaSold).clamp(0, bmBetaCap);
    bmAppliedRefCode = prefs.getString('bm_applied_ref_code') ?? bmAppliedRefCode;
    if (bmAppliedRefCode.isNotEmpty) { bmDiscountPercent = 30; bmFinalSubPrice = 349300; }
    for (final k in prefs.getKeys()) {
      final v = prefs.get(k);
      if (v is String) {
        final vt = v.trim();
        if (RegExp(r'^(?:98|09|\+98)\d{8,10}$').hasMatch(vt) || (vt.contains('@') && vt.contains('.'))) {
          bmUserPhoneGlobal = vt;
          break;
        }
      }
    }
    final uri = Uri.parse('https://server.matin-mohammadi.ir/api/beta-status?phone=' + Uri.encodeComponent(bmUserPhoneGlobal) + '&version=' + bmCurrentAppVersion.toString());
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) {
      final d = jsonDecode(res.body);
      if (d is Map) {
        bmBetaCap = int.tryParse((d['betaCap'] ?? 1000).toString()) ?? 1000;
        bmBetaSold = int.tryParse((d['betaSold'] ?? 1).toString()) ?? 1;
        bmBetaRemaining = int.tryParse((d['betaRemaining'] ?? (bmBetaCap - bmBetaSold)).toString()) ?? (bmBetaCap - bmBetaSold);
        bmBetaIsFull = bmBetaRemaining <= 0;
        bmRefInvitedCount = int.tryParse((d['invitedCount'] ?? 0).toString()) ?? 0;
        bmRefBonusDays = int.tryParse((d['bonusDaysEarned'] ?? 0).toString()) ?? 0;
        bmRefActiveDaysLeft = int.tryParse((d['activeBonusDaysLeft'] ?? 0).toString()) ?? 0;
        bmForceUpdateRequired = d['forceUpdate'] == true;
        if (d['forceUpdateTitle'] != null) bmForceUpdateTitle = d['forceUpdateTitle'].toString();
        if (d['forceUpdateMessage'] != null) bmForceUpdateMsg = d['forceUpdateMessage'].toString();
        final srvRef = (d['appliedReferralCode'] ?? '').toString().trim();
        if (srvRef.isNotEmpty) {
          bmAppliedRefCode = srvRef;
          bmDiscountPercent = 30;
          bmFinalSubPrice = 349300;
          await prefs.setString('bm_applied_ref_code', srvRef);
        }
        await prefs.setInt('bm_beta_sold_v1', bmBetaSold);
        if (d['welcomeGrantedNow'] == true && context != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🎁 ایول! به خاطر ثبت‌نامت در بادی‌مود، ۱ روز اشتراک VIP رایگان برات فعال شد تا همه امکانات رو تست کنی! 🔥💪'), backgroundColor: Color(0xFF00C896), duration: Duration(seconds: 10)));
        }
        if (bmForceUpdateRequired && context != null && context.mounted) {
          bmShowForceUpdateModalIfNeeded(context);
        }
        if (onUpdated != null) onUpdated();
      }
    }
  } catch (_) {}
}

Future<void> bmSubmitFriendReferralCode(BuildContext context, VoidCallback onRefresh) async {
  final rawCode = bmRefInputCtrl.text.trim();
  if (rawCode.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(duration: const Duration(seconds: 10), content: Text('رفیق اول کد معرف دوستت رو وارد کن! ✍️')));
    return;
  }
  bmRefSubmitting = true;
  onRefresh();
  try {
    await bmSyncBetaCountdown(context: context);
    final devId = await bmGetOrCreateDeviceId();
    final res = await http.post(
      Uri.parse('https://server.matin-mohammadi.ir/api/referral'),
      headers: {'Content-Type': 'application/json', 'X-Device-ID': devId},
      body: jsonEncode({'action': 'apply_referral', 'phone': bmUserPhoneGlobal, 'referralCode': rawCode, 'deviceId': devId}),
    ).timeout(const Duration(seconds: 12));
    final d = jsonDecode(utf8.decode(res.bodyBytes));
    if ((d is Map && d['selfReferralCheat'] == true) || res.statusCode == 403) {
      if (context.mounted) {
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF0E141B),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Colors.amber, width: 1.5),
            ),
            title: const Text(
              '🕵️‍♂️ مچت رو گرفتم!',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w900, color: Colors.amber),
            ),
            content: const Text(
              'نمیتونی سر من کلاه بزاری 😂\nبه اکانت خودت نمیتونی دعوت بدی، نمیتونی تقلب کنی 😉\nکد رو به دوست واقعیت بفرست یا کنسل کن',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.7, fontSize: 14, color: Colors.white),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text('باشه، کنسل کن 😅', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        );
      }
      bmRefSubmitting = false;
      onRefresh();
      return;
    }
    if (res.statusCode == 200 && d['ok'] == true) {
      final prefs = await SharedPreferences.getInstance();
      bmAppliedRefCode = (d['appliedReferralCode'] ?? rawCode).toString();
      bmDiscountPercent = 30;
      bmFinalSubPrice = 349300;
      await prefs.setString('bm_applied_ref_code', bmAppliedRefCode);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration: const Duration(seconds: 10), content: Text((d['message'] ?? 'تبریک! ۳۰٪ تخفیف فاز بتا برات فعال شد! 🎉').toString()), backgroundColor: const Color(0xFF00C896)));
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration: const Duration(seconds: 10), content: Text((d['error'] ?? 'کد معرف نامعتبره رفیق!').toString()), backgroundColor: Colors.redAccent));
      }
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(duration: const Duration(seconds: 10), content: Text('خطا در ارتباط با سرور کلودفلر! اینترنتت رو چک کن رفیق.'), backgroundColor: Colors.redAccent));
    }
  }
  bmRefSubmitting = false;
  onRefresh();
}

Widget bmBuildBetaCountdownBanner(VoidCallback onRefresh) {
  final double ratio = (bmBetaRemaining / bmBetaCap).clamp(0.0, 1.0);
  final myCode = bmGetMyReferralCode();
  return Builder(
    builder: (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 10, bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bmYellowBoxColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.black26, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      bmBetaIsFull ? '⛔ ظرفیت ۱۰۰۰ نفری فاز بتا تکمیل شد!' : '⏳ ظرفیت باقی‌مانده فاز بتا: $bmBetaRemaining از $bmBetaCap نفر 🔥',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: bmOnYellowBoxColor),
                    ),
                  ),
                  InkWell(
                    onTap: () => bmSyncBetaCountdown(context: ctx, onUpdated: onRefresh),
                    child: Icon(Icons.sync_rounded, size: 18, color: bmOnYellowBoxColor),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 7,
                  backgroundColor: Colors.black26,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0F172A)),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                bmDiscountPercent == 30
                    ? '🎉 ۳۰٪ تخفیف دعوت دوست برات فعاله! مبلغ اشتراک تو: ۳۴۹,۳۰۰ تومان (به جای ۴۹۹,۰۰۰ تومان)'
                    : '🎁 ۱ روز اشتراک رایگان برای هر ثبت‌نام جدید! (ظرفیت فاز بتا: ۱۰۰۰ نفر ⚡)',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: bmOnYellowBoxColor),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bmSurfaceColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF00E5A3).withOpacity(0.55)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.card_giftcard_rounded, color: Color(0xFF00E5A3), size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'دعوت از رفیق: ۳۰٪ تخفیف برای دوستت + ۳ روز اشتراک رایگان برای تو! 🎁🤝',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: bmTextColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'کد دعوت اختصاصی خودت رو بفرست برای رفیقت؛ وقتی با کد تو ثبت‌نام کنه ۳۰٪ تخفیف اشتراک فاز بتا می‌گیره (۳۴۹,۳۰۰ تومان) و به محض خرید اشتراک، ۳ روز اشتراک کامل رایگان به اکانت تو اضافه میشه! 🔥',
                style: TextStyle(fontSize: 11, color: bmTextSubColor, height: 1.45),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(color: bmCardColor, borderRadius: BorderRadius.circular(10), border: Border.all(color: bmBorderColor)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('کد دعوت تو: $myCode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: bmTextColor)),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E5A3), foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                      onPressed: () {
                        final inviteMsg = 'رفیق بیا توی برنامه بادی‌مود (مربی هوشمند بدنسازی و تغذیه)! 💪🔥\nبه محض ورود ۱ روز اشتراک رایگان می‌گیری و موقع خرید اشتراک هم این کد دعوت (آیدی اکانت من) رو داخل برنامه بزن تا ۳۰٪ تخفیف بگیری (۳۴۹,۳۰۰ تومن به جای ۴۹۹,۰۰۰ تومن)! 🚀\n\nکد دعوت من (روش بزن تا کپی بشه 👇):\n`$myCode`';
                        Clipboard.setData(ClipboardData(text: inviteMsg));
                        ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(duration: const Duration(seconds: 10), content: Text('✅ کد دعوت اختصاصیت کپی شد! بفرست برای رفیقت 🤝🔥'), backgroundColor: Color(0xFF00C896)));
                      },
                      icon: const Icon(Icons.copy_rounded, size: 15, color: Colors.black),
                      label: const Text('کپی کد دعوت 👆', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black)),
                    ),
                  ],
                ),
              ),
              if (bmRefBonusDays > 0) ...[
                const SizedBox(height: 6),
                Text('🏆 دوستان خریدکرده: $bmRefInvitedCount نفر | مجموع اشتراک رایگان هدیه تو: $bmRefBonusDays روز (فعال باقی‌مانده: $bmRefActiveDaysLeft روز) ✨', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF00E5A3))),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: bmRefInputCtrl,
                      style: TextStyle(fontSize: 12.5, color: bmTextColor),
                      decoration: InputDecoration(
                        hintText: bmAppliedRefCode.isNotEmpty ? 'کد فعال: $bmAppliedRefCode (۳۰٪ تخفیف)' : 'کد دعوت رفیقت رو داری؟ (مثلاً BM-12345678910)',
                        hintStyle: TextStyle(fontSize: 11, color: bmTextMutedColor),
                        isDense: true,
                        filled: true,
                        fillColor: bmCardColor,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: bmBorderColor)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: bmYellowBoxColor, foregroundColor: bmOnYellowBoxColor, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    onPressed: bmRefSubmitting ? null : () => bmSubmitFriendReferralCode(ctx, onRefresh),
                    child: Text(bmRefSubmitting ? '...' : 'دریافت ۳۰٪ تخفیف', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: bmOnYellowBoxColor)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
// --- [END BETA COUNTDOWN ENGINE] ---
// --- [BODYMOD 5-SECOND LIVE COUNTDOWN TIMER FOR ALL AI REQUESTS] ---
final ValueNotifier<int> bmAiCooldownSec = ValueNotifier<int>(0);
Timer? _bmCooldownTimer;

void bmStartAiCooldown5s() {
  _bmCooldownTimer?.cancel();
  bmAiCooldownSec.value = 5;
  _bmCooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
    if (bmAiCooldownSec.value <= 1) {
      bmAiCooldownSec.value = 0;
      t.cancel();
    } else {
      bmAiCooldownSec.value -= 1;
    }
  });
}

bool bmTryAcquireAiCooldown(BuildContext? context) {
  if (bmAiCooldownSec.value > 0) {
    if (context != null && context.mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration: const Duration(seconds: 10), 
        content: ValueListenableBuilder<int>(
          valueListenable: bmAiCooldownSec,
          builder: (_, sec, __) => Text(sec > 0 ? '⏳ رفیق برای جلوگیری از فشار به سرور، $sec ثانیه صبر کن... ($sec تا ۰)' : '✅ الان می‌تونی دوباره بفرستی رفیق! 🚀'),
        ),
        backgroundColor: const Color(0xFFFBBF24),
      ));
    }
    return false;
  }
  bmStartAiCooldown5s();
  return true;
}
// --- [END 5-SECOND AI COOLDOWN] ---
void main() async {
  WidgetsFlutterBinding.ensureInitialized(); bmSyncBetaCountdown(); await bmLoadSavedAiWorkouts();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: bmBgColor,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final controller = BodyModController();
  await controller.initialize();

  runApp(BodyModApp(controller: controller));
}

// ============================================================================
// 1. PRODUCTION CONFIGURATION & CONSTANTS
// ============================================================================

class AppConfig {
  static const String appName = 'BodyMod AI';
  static const String appVersion = '2.43.76';
  static const String packageName = 'ir.matinmohammadi.bodymod';
  static const String serverBaseUrl = 'https://server.matin-mohammadi.ir';

  // آیدی کانال رسمی بادی‌مود (بالای تمام صفحات نمایش داده می‌شود)
  static const String channelId = '@bodymod_channel';
  static const String channelUrlBale = 'https://ble.ir/bodymod_channel';
  static const String channelUrlTelegram = 'https://t.me/bodymod_channel';

  // محدودیت فاز بتا روی Free Tier گوگل
  static const int betaMaxSubscribers = 1000;

  // قیمت اشتراک ۱ ماهه (تومان)
  static const int monthlySubscriptionPriceToman = 499000;
  static const String monthlySubscriptionSku = 'bodymod_sub_499k';

  // مبالغ حمایت مالی چندباره و نامحدود (Consumable IAP در بازار و مایکت)
  static const List<Map<String, dynamic>> donationTiers = [
    {
      'sku': 'donate_10k',
      'amount': 10000,
      'label': '۱۰ هزار تومن 🌱',
      'desc': 'حمایت گرم و رفیقانه',
    },
    {
      'sku': 'donate_50k',
      'amount': 50000,
      'label': '۵۰ هزار تومن ⚡',
      'desc': 'کمک به ارتقای سرورها',
    },
    {
      'sku': 'donate_100k',
      'amount': 100000,
      'label': '۱۰۰ هزار تومن 🔥',
      'desc': 'شتاب‌دهنده خروج از فاز بتا',
    },
    {
      'sku': 'donate_500k',
      'amount': 500000,
      'label': '۵۰۰ هزار تومن 🚀',
      'desc': 'حامی ویژه زیرساخت هوش مصنوعی',
    },
    {
      'sku': 'donate_1m',
      'amount': 1000000,
      'label': '۱ میلیون تومن 👑💎',
      'desc': 'حامی طلایی و اسطوره‌ای بادی‌مود',
    },
  ];

  // سوییچ بادی‌کوین (برای آینده پس از خرید API پولی گوگل)
  static bool useBodyCoinSystem = false;

  // کانال ارتباطی نیتیو با درگاه پرداخت کافه‌بازار (Poolakey) / مایکت (Myket IAB)
  static const MethodChannel marketBillingChannel = MethodChannel(
    'ir.matinmohammadi.bodymod/billing',
  );
  static const MethodChannel nativeNotificationChannel = MethodChannel(
    'ir.matinmohammadi.bodymod/notifications',
  );

  static String normalizeDigits(String input) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    var out = input;
    for (int i = 0; i < 10; i++) {
      out = out.replaceAll(persian[i], i.toString());
      out = out.replaceAll(arabic[i], i.toString());
    }
    return out.trim();
  }

  // متن راهنمای داخل کادر حافظه هوش مصنوعی (با تایپ کردن کاربر خودکار پاک می‌شود)
  static const String aiMemoryHintText =
      'مثال (با تایپ کردن شما این متن پاک می‌شه):\n'
      '۱. بیماری خاص، آسیب‌دیدگی مفصلی یا دیسک کمر داری؟ داروی خاصی مصرف می‌کنی؟\n'
      '۲. به چه خوراکی‌هایی حساسیت داری یا اصلاً دوست نداری؟\n'
      '۳. ساعت خوابت چطوره، شیفت کاری داری یا نکته دیگه‌ای هست که مربی باید همیشه یادش بمونه؟\n'
      '🔒 خیالت راحت رفیق! اطلاعاتت و حریم خصوصیت به صورت ۱۰۰٪ امن محافظت میشه.';

  // ۴ سطح وضعیت اقتصادی و میزان درآمد ماهانه
  static const String budgetBase = 'base';
  static const String budgetMid = 'mid';
  static const String budgetFlagship = 'flagship';
  static const String budgetVip = 'vip';

  static const Map<String, String> budgetTierOptions = {
    budgetBase: 'پایه زیر ۲۰ میلیون تومن',
    budgetMid: 'میان رده ۲۰ تا ۵۰ میلیون تومن',
    budgetFlagship: 'پرچمدار ۵۰ تا ۱۰۰ میلیون تومن',
    budgetVip: 'ویژه (VIP) بالای ۱۰۰ میلیون تومن',
  };

  static String budgetLabel(String key) =>
      budgetTierOptions[key] ?? budgetTierOptions[budgetBase]!;

  // ۶ گزینه دقیق هدف بدنسازی و تناسب اندام
  static const Map<String, String> goalOptions = {
    'loss_fat': 'کاهش وزن و چربی سوزی',
    'maintain_health': 'تثبیت وزن و سلامت عمومی',
    'gain_bulk': 'افزایش وزن عمومی (حجم گیری)',
    'gain_muscle': 'افزایش وزن و عضله سازی',
    'maintain_muscle': 'تثبیت وزن و عضله سازی',
    'loss_muscle': 'کاهش وزن و عضله سازی',
  };

  static String goalLabel(String key) =>
      goalOptions[key] ?? goalOptions['gain_muscle']!;

  // گزینه‌های تعداد روزهای تمرین در هفته
  static const Map<String, String> workoutDaysOptions = {
    'none': 'نیازی به تمرین ندارم (افزایش یا تثبیت وزن)',
    'd1': '۱ روز در هفته',
    'd2': '۲ روز در هفته',
    'd3': '۳ روز در هفته',
    'd4': '۴ روز در هفته',
    'd5': '۵ روز در هفته',
    'd6': '۶ روز در هفته',
    'd7': 'هرروز (۷ روز هفته)',
  };

  static String workoutDaysLabel(String key) =>
      workoutDaysOptions[key] ?? workoutDaysOptions['d3']!;

  // محاسبه تخمینی توکن و بادی‌کوین (برای Long-Press روی دکمه ارسال)
  static Map<String, int> estimateTokenAndCoinCost(
    String text, {
    bool hasImage = false,
    String memoryText = '',
  }) {
    final cleanText = text.trim();
    final charCount = cleanText.length + memoryText.trim().length;
    const int baseSystemTokens = 320;
    final int textTokens = (charCount / 3.2).ceil();
    final int imageTokens = hasImage ? 560 : 0;
    const int estimatedOutputTokens = 450;
    final int totalTokens =
        baseSystemTokens + textTokens + imageTokens + estimatedOutputTokens;
    final int bodyCoins = math.max(1, (totalTokens / 250).ceil());
    return {
      'tokens': totalTokens,
      'coins': bodyCoins,
      'inputTokens': baseSystemTokens + textTokens + imageTokens,
      'outputTokens': estimatedOutputTokens,
    };
  }
}

// ============================================================================
// 2. THEME & DESIGN TOKENS (OBSIDIAN NEON + LIGHT MODE)
// ============================================================================

class BMColors {
  static Color get bgDark => bmBgColor;
  static Color get surfaceDark => bmCardColor;
  static Color get cardDark => bmCardColor;
  static Color get cardBorderDark => bmBorderColor;

  static Color get neonCyan => bmIsDarkTheme ? const Color(0xFF00F5D4) : const Color(0xFF0D9488);
  static Color get neonGreen => bmIsDarkTheme ? const Color(0xFF10B981) : const Color(0xFF059669);
  static const Color electricBlue = Color(0xFF2563EB);
  static const Color flameOrange = Color(0xFFEA580C);
  static const Color dangerRed = Color(0xFFDC2626);
  static Color get warningAmber => bmIsDarkTheme ? const Color(0xFFF59E0B) : const Color(0xFFD97706);
  static Color get whaleGold => bmIsDarkTheme ? const Color(0xFFFFD700) : const Color(0xFFB45309);
  static const Color purpleAccent = Color(0xFF7C3AED);

  static const Color bgLight = Color(0xFFF1F5F9);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardBorderLight = Color(0xFFCBD5E1);
}

class BMTheme {
  static ThemeData dark() {
    return ThemeData(
      snackBarTheme: const SnackBarThemeData(showCloseIcon: true, closeIconColor: Colors.white),
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0B0F17),
      primaryColor: const Color(0xFF00F5D4),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF00F5D4),
        secondary: Color(0xFF10B981),
        surface: Color(0xFF151B26),
        onSurface: Color(0xFFFFFFFF),
        error: Color(0xFFEF4444),
      ),
      cardColor: const Color(0xFF151B26),
      dividerColor: const Color(0xFF334155),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0B0F17),
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          fontSize: 17.5,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF151B26),
        labelStyle: const TextStyle(color: Color(0xFFE2E8F0)),
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF00F5D4), width: 1.8),
        ),
      ),
    );
  }

  static ThemeData light() {
    return ThemeData(
      snackBarTheme: const SnackBarThemeData(showCloseIcon: true, closeIconColor: Colors.white),
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      primaryColor: const Color(0xFF0D9488),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF0D9488),
        secondary: Color(0xFF059669),
        surface: Color(0xFFFFFFFF),
        onSurface: Color(0xFF0F172A),
        error: Color(0xFFDC2626),
      ),
      cardColor: const Color(0xFFFFFFFF),
      dividerColor: const Color(0xFFCBD5E1),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFFFFFFF),
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: Color(0xFF0F172A)),
        titleTextStyle: TextStyle(
          fontSize: 17.5,
          fontWeight: FontWeight.w900,
          color: Color(0xFF0F172A),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        labelStyle: const TextStyle(color: Color(0xFF334155)),
        hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF0D9488), width: 1.8),
        ),
      ),
    );
  }
}

// ============================================================================
// 3. TOP CHANNEL BANNER WIDGET (DISPLAYED AT THE TOP OF ALL PAGES)
// ============================================================================

class BodyModTopChannelBanner extends StatelessWidget {
  const BodyModTopChannelBanner({super.key});

  Future<void> _openChannel(BuildContext context) async {
    bmShowResponsiveSheet(
      context: context,
      backgroundColor: BMColors.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('📢🎁 ', style: TextStyle(fontSize: 24)),
                Expanded(
                  child: Text(
                    'کانال رسمی بادی‌مود (@bodymod_channel)',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16.5,
                      color: bmTextColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'کدهای تخفیف اشتراک، اطلاعیه‌های مهم و نکات طلایی فقط توی کانال رسمی منتشر میشه رفیق! از کدوم پیام‌رسان می‌خوای وارد بشی؟ 👇',
              style: TextStyle(color: bmTextSubColor, fontSize: 13, height: 1.55),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BMColors.neonCyan,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  final uri = Uri.parse(AppConfig.channelUrlBale);
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text(
                  'باز کردن کانال در پیام‌رسان بله 🇮🇷',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: BMColors.neonCyan,
                  side: BorderSide(color: BMColors.neonCyan),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  final uri = Uri.parse(AppConfig.channelUrlTelegram);
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
                icon: const Icon(Icons.telegram_rounded, size: 18),
                label: const Text(
                  'باز کردن در تلگرام (@bodymod_channel)',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () {
                  Clipboard.setData(
                    const ClipboardData(text: AppConfig.channelId),
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(duration: const Duration(seconds: 10), 
                      content: Text(
                        'آیدی کانال (@bodymod_channel) کپی شد رفیق! 📋✅',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 17),
                label: const Text('کپی کردن آیدی @bodymod_channel'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) { 
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openChannel(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [bmSurfaceColor, bmSurfaceColor],
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: BMColors.neonCyan, width: 1.4),
            boxShadow: [
              BoxShadow(
                color: BMColors.neonCyan.withOpacity(0.14),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BMColors.neonCyan.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('📢', style: TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'لینک کانال بادی‌مود',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14.5,
                              color: BMColors.neonCyan,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: bmIsDarkTheme ? Colors.black38 : Colors.black12,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: bmBorderColor),
                          ),
                          child: Text(
                            '@bodymod_channel',
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: bmTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'کدهای تخفیف فقط توی کانال منتشر میشه 🎁🔥',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: bmTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 15,
                color: BMColors.neonCyan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 4. DATA MODELS & COMPREHENSIVE GRANULAR FOOD BANK (95+ ITEMS)
// ============================================================================

enum StreakVisualState {
  redFire, // 🔥 امروز ثبت شده و آتیش روشنه
  blueFrozen, // 💙 استریک قبلی هست اما امروز هنوز ثبت نشده (در خطر یخ‌زدگی)
  deadSkull, // 💀 استریک ۰ یا خاموش شده
}

class UserProfileModel {
  String userKey;
  String sessionToken;
  String email;
  String phone;
  String displayName;
  String photoUrl;
  String birthDate;
  int age;
  String gender; // 'male' | 'female'
  double heightCm;
  double weightKg;
  double targetWeightKg;
  String goal; // یکی از ۶ هدف دقیق
  String workoutDaysPerWeek; // 'none', 'd1' .. 'd7'
  String workoutPlace; // 'home_dumbbell', 'gym', 'bodyweight'
  List<String> targetMuscles;
  String budgetTier; // 'base', 'mid', 'flagship', 'vip'
  String supplementPreference; // 'commercial', 'homemade'
  String preferredModel; // 'gemini-3.5-flash-lite' | 'gemini-3.5-flash-lite'
  String aiCoachMemory;
  String city;
  bool isLoggedIn;
  bool isProfileCompleted;
  bool hasActiveSubscription;
  bool isFreeTrial;
  bool freeTrialClaimed;
  String subscriptionTier;
  int subscriptionDaysRemaining;
  int subscriptionExpiresAt;
  int bodyCoinsBalance;
  int totalDonatedToman;
  int donationsCount;
  bool isAdmin; // فقط وقتی سرور کلودفلر تایید کنه مدیرعامل هستی true میشه!

  UserProfileModel({
    this.userKey = '',
    this.sessionToken = '',
    this.email = '',
    this.phone = '',
    this.displayName = '',
    this.photoUrl = '',
    this.birthDate = '',
    this.city = '',
    this.age = 21,
    this.gender = 'male',
    this.heightCm = 175,
    this.weightKg = 70,
    this.targetWeightKg = 75,
    this.goal = 'gain_muscle',
    this.workoutDaysPerWeek = 'd3',
    this.workoutPlace = 'home_dumbbell',
    this.targetMuscles = const ['کل بدن'],
    this.budgetTier = AppConfig.budgetBase,
    this.supplementPreference = 'commercial',
    this.preferredModel = 'gemini-3.5-flash-lite',
    this.aiCoachMemory = '',
    this.isLoggedIn = false,
    this.isProfileCompleted = false,
    this.hasActiveSubscription = false,
    this.isFreeTrial = false,
    this.freeTrialClaimed = false,
    this.subscriptionTier = 'بدون اشتراک',
    this.subscriptionDaysRemaining = 0,
    this.subscriptionExpiresAt = 0,
    this.bodyCoinsBalance = 0,
    this.totalDonatedToman = 0,
    this.donationsCount = 0,
    this.isAdmin = false,
  });

  double get bmi {
    if (heightCm <= 0) return 22.0;
    final hMeter = heightCm / 100.0;
    return weightKg / (hMeter * hMeter);
  }

  int get recommendedDailyCalories {
    double bmr =
        (10 * weightKg) +
        (6.25 * heightCm) -
        (5 * age) +
        (gender == 'male' ? 5 : -161);
    double multiplier = 1.45;
    switch (workoutDaysPerWeek) {
      case 'none':
        multiplier = 1.2;
        break;
      case 'd1':
      case 'd2':
        multiplier = 1.35;
        break;
      case 'd3':
      case 'd4':
        multiplier = 1.55;
        break;
      case 'd5':
      case 'd6':
        multiplier = 1.725;
        break;
      case 'd7':
        multiplier = 1.9;
        break;
    }
    double tdee = bmr * multiplier;
    switch (goal) {
      case 'loss_fat':
        return (tdee - 500).round().clamp(1200, 4200);
      case 'loss_muscle':
        return (tdee - 300).round().clamp(1350, 4300);
      case 'gain_bulk':
        return (tdee + 480).round().clamp(1600, 5000);
      case 'gain_muscle':
        return (tdee + 320).round().clamp(1600, 4800);
      case 'maintain_muscle':
      case 'maintain_health':
      default:
        return tdee.round().clamp(1400, 4500);
    }
  }

  Map<String, int> get recommendedMacros {
    final totalCal = recommendedDailyCalories;
    final bool muscleFocus = goal.contains('muscle');
    final int proteinGrams =
        (weightKg * (muscleFocus ? 2.1 : 1.7)).round().clamp(60, 260);
    final int fatGrams = ((totalCal * 0.26) / 9.0).round().clamp(35, 130);
    final int remainingCal = math.max(
      200,
      totalCal - (proteinGrams * 4) - (fatGrams * 9),
    );
    final int carbGrams = (remainingCal / 4.0).round();
    return {
      'calories': totalCal,
      'protein': proteinGrams,
      'carbs': carbGrams,
      'fat': fatGrams,
    };
  }

  // آیا کاربر مجاز به خرید یا تمدید اشتراک هست؟ (بدون اشتراک یا در روزهای ۲۸ تا ۳۱ یعنی <= ۳ روز باقی‌مانده)
  bool get canPurchaseOrRenewSubscription {
    if (isAdmin) return false;
    if (!hasActiveSubscription || isFreeTrial) return true;
    return subscriptionDaysRemaining <= 3;
  }

  Map<String, dynamic> toJson() => {
    'userKey': userKey,
    'sessionToken': sessionToken,
    'email': email,
    'phone': phone,
    'displayName': displayName,
    'name': displayName,
    'photoUrl': photoUrl,
    'birthDate': birthDate,
    'city': city,
    'age': age,
    'gender': gender,
    'heightCm': heightCm,
    'height': heightCm,
    'weightKg': weightKg,
    'weight': weightKg,
    'targetWeightKg': targetWeightKg,
    'goal': goal,
    'workoutDaysPerWeek': workoutDaysPerWeek,
    'workoutPlace': workoutPlace,
    'targetMuscles': targetMuscles,
    'budgetTier': budgetTier,
    'economicStatus': budgetTier,
    'supplementPreference': supplementPreference,
    'preferredModel': preferredModel,
    'aiCoachMemory': aiCoachMemory,
    'isLoggedIn': isLoggedIn,
    'isProfileCompleted': isProfileCompleted,
    'hasActiveSubscription': hasActiveSubscription,
    'isFreeTrial': isFreeTrial,
    'freeTrialClaimed': freeTrialClaimed,
    'subscriptionTier': subscriptionTier,
    'subscriptionDaysRemaining': subscriptionDaysRemaining,
    'subscriptionExpiresAt': subscriptionExpiresAt,
    'bodyCoinsBalance': bodyCoinsBalance,
    'totalDonatedToman': totalDonatedToman,
    'donationsCount': donationsCount,
    'isAdmin': isAdmin,
  };

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      userKey: (json['userKey'] ?? json['email'] ?? json['phone'] ?? '')
          .toString(),
      sessionToken: (json['sessionToken'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      displayName: (json['displayName'] ?? json['name'] ?? '').toString(),
      photoUrl: (json['photoUrl'] ?? json['picture'] ?? '').toString(),
      birthDate: (json['birthDate'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      age: (json['age'] as num?)?.toInt() ?? 21,
      gender: (json['gender'] ?? 'male').toString(),
      heightCm:
          (json['heightCm'] as num?)?.toDouble() ??
          (json['height'] as num?)?.toDouble() ??
          175.0,
      weightKg:
          (json['weightKg'] as num?)?.toDouble() ??
          (json['weight'] as num?)?.toDouble() ??
          70.0,
      targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble() ?? 75.0,
      goal: (json['goal'] ?? 'gain_muscle').toString(),
      workoutDaysPerWeek: (json['workoutDaysPerWeek'] ?? 'd3').toString(),
      workoutPlace: (json['workoutPlace'] ?? 'home_dumbbell').toString(),
      targetMuscles: (json['targetMuscles'] is List && (json['targetMuscles'] as List).isNotEmpty)
          ? (json['targetMuscles'] as List).map((e) => e.toString()).toList()
          : const ['کل بدن'],
      budgetTier:
          (json['budgetTier'] ?? json['economicStatus'] ?? AppConfig.budgetBase)
              .toString(),
      supplementPreference: (json['supplementPreference'] ?? 'commercial')
          .toString(),
      preferredModel: (json['preferredModel'] ?? 'gemini-3.5-flash-lite')
          .toString(),
      aiCoachMemory: (json['aiCoachMemory'] ?? '').toString(),
      isLoggedIn: json['isLoggedIn'] == true,
      isProfileCompleted: json['isProfileCompleted'] == true,
      hasActiveSubscription: json['hasActiveSubscription'] == true,
      isFreeTrial: json['isFreeTrial'] == true,
      freeTrialClaimed: json['freeTrialClaimed'] == true,
      subscriptionTier: (json['subscriptionTier'] ?? 'بدون اشتراک').toString(),
      subscriptionDaysRemaining:
          (json['subscriptionDaysRemaining'] as num?)?.toInt() ?? 0,
      subscriptionExpiresAt:
          (json['subscriptionExpiresAt'] as num?)?.toInt() ?? 0,
      bodyCoinsBalance: (json['bodyCoinsBalance'] as num?)?.toInt() ?? 0,
      totalDonatedToman: (json['totalDonatedToman'] as num?)?.toInt() ?? 0,
      donationsCount: (json['donationsCount'] as num?)?.toInt() ?? 0,
      isAdmin: json['isAdmin'] == true,
    );
  }
}

class FoodLogItem {
  final String id;
  final String title;
  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final String timeLabel;
  final String emoji;

  FoodLogItem({
    required this.id,
    required this.title,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.timeLabel,
    this.emoji = '🍽️',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'calories': calories,
    'proteinG': proteinG,
    'carbsG': carbsG,
    'fatG': fatG,
    'timeLabel': timeLabel,
    'emoji': emoji,
  };

  factory FoodLogItem.fromJson(Map<String, dynamic> json) => FoodLogItem(
    id: (json['id'] ?? '').toString(),
    title: (json['title'] ?? '').toString(),
    calories: (json['calories'] as num?)?.toInt() ?? 0,
    proteinG: (json['proteinG'] as num?)?.toInt() ?? 0,
    carbsG: (json['carbsG'] as num?)?.toInt() ?? 0,
    fatG: (json['fatG'] as num?)?.toInt() ?? 0,
    timeLabel: (json['timeLabel'] ?? '').toString(),
    emoji: (json['emoji'] ?? '🍽️').toString(),
  );
}

// آیتم بانک جامع خوراکی‌ها بر پایه کوچک‌ترین واحد طبیعی
class FoodBankUnitItem {
  final String id;
  final String category;
  final String title;
  final String baseUnitName; // مثلاً: 'عدد'، 'قاشق غذاخوری'، 'قاشق مرباخوری'، 'کف دست'، 'لیوان'، 'پیاله'، 'کاسه'، 'بشقاب'، 'سیخ'، 'برش'
  final int caloriesPerUnit;
  final double proteinPerUnit;
  final double carbsPerUnit;
  final double fatPerUnit;
  final String emoji;
  final Map<String, double> alternateUnitsMultiplier;

  const FoodBankUnitItem({
    required this.id,
    required this.category,
    required this.title,
    required this.baseUnitName,
    required this.caloriesPerUnit,
    required this.proteinPerUnit,
    required this.carbsPerUnit,
    required this.fatPerUnit,
    required this.emoji,
    this.alternateUnitsMultiplier = const {},
  });
}

class ComprehensiveFoodBankCatalog {
  static const List<String> categories = [
    'همه 🌟',
    'غذاهای ایرانی و پلو 🍛',
    'پروتئین و بدنسازی 🥩',
    'نان و صبحانه 🍳',
    'میوه و سبزیجات 🍎',
    'آجیل و خشکبار 🥜',
    'تنقلات و دسر 🍫',
    'نوشیدنی و شیک ☕',
    'فست‌فود و ساندویچ 🍕',
  ];

  // بانک جامع خوراکی‌ها با کوچک‌ترین واحد ممکن + ضرایب تبدیل به واحدهای بزرگ‌تر
  static const List<FoodBankUnitItem> allItems = [
    // --- پروتئین و بدنسازی 🥩 ---
    FoodBankUnitItem(
      id: 'p_egg_whole',
      category: 'پروتئین و بدنسازی 🥩',
      title: 'تخم‌مرغ کامل (آب‌پز یا نیمرو کم‌روغن)',
      baseUnitName: 'عدد',
      caloriesPerUnit: 78,
      proteinPerUnit: 6.5,
      carbsPerUnit: 0.6,
      fatPerUnit: 5.3,
      emoji: '🥚',
      alternateUnitsMultiplier: {'عدد': 1.0, 'بشقاب (۳ عدد)': 3.0},
    ),
    FoodBankUnitItem(
      id: 'p_egg_white',
      category: 'پروتئین و بدنسازی 🥩',
      title: 'سفیده تخم‌مرغ خالص',
      baseUnitName: 'عدد',
      caloriesPerUnit: 17,
      proteinPerUnit: 3.6,
      carbsPerUnit: 0.2,
      fatPerUnit: 0.1,
      emoji: '🥚',
      alternateUnitsMultiplier: {'عدد': 1.0, 'لیوان (۶ سفیده)': 6.0},
    ),
    FoodBankUnitItem(
      id: 'p_chicken_breast',
      category: 'پروتئین و بدنسازی 🥩',
      title: 'سینه مرغ پخته یا گریل',
      baseUnitName: 'تکه (۳۰ گرم)',
      caloriesPerUnit: 50,
      proteinPerUnit: 9.3,
      carbsPerUnit: 0.0,
      fatPerUnit: 1.1,
      emoji: '🍗',
      alternateUnitsMultiplier: {
        'تکه (۳۰ گرم)': 1.0,
        'کف دست (۱۰۰ گرم)': 3.3,
        'پرس کامل (۲۰۰ گرم)': 6.6,
      },
    ),
    FoodBankUnitItem(
      id: 'p_chicken_thigh',
      category: 'پروتئین و بدنسازی 🥩',
      title: 'ران مرغ پخته (بدون پوست)',
      baseUnitName: 'تکه (۳۰ گرم)',
      caloriesPerUnit: 62,
      proteinPerUnit: 7.8,
      carbsPerUnit: 0.0,
      fatPerUnit: 3.2,
      emoji: '🍗',
      alternateUnitsMultiplier: {
        'تکه (۳۰ گرم)': 1.0,
        'عدد متوسط': 3.5,
        'پرس (۲ عدد)': 7.0,
      },
    ),
    FoodBankUnitItem(
      id: 'p_beef_lean',
      category: 'پروتئین و بدنسازی 🥩',
      title: 'گوشت قرمز لخم (گوساله یا گوسفندی کم‌چرب)',
      baseUnitName: 'تکه خورشتی (۲۵ گرم)',
      caloriesPerUnit: 60,
      proteinPerUnit: 6.8,
      carbsPerUnit: 0.0,
      fatPerUnit: 3.5,
      emoji: '🥩',
      alternateUnitsMultiplier: {
        'تکه خورشتی (۲۵ گرم)': 1.0,
        'کف دست (۱۰۰ گرم)': 4.0,
        'بشقاب استیک (۲۰۰ گرم)': 8.0,
      },
    ),
    FoodBankUnitItem(
      id: 'p_tuna',
      category: 'پروتئین و بدنسازی 🥩',
      title: 'تن ماهی (آب‌کش‌شده از روغن)',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 38,
      proteinPerUnit: 6.5,
      carbsPerUnit: 0.0,
      fatPerUnit: 1.3,
      emoji: '🐟',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'نصف قوطی': 3.0,
        'قوطی کامل': 6.0,
      },
    ),
    FoodBankUnitItem(
      id: 'p_fish_grilled',
      category: 'پروتئین و بدنسازی 🥩',
      title: 'ماهی کبابی یا بخارپز (سالمون / قزل‌آلا)',
      baseUnitName: 'تکه (۳۰ گرم)',
      caloriesPerUnit: 58,
      proteinPerUnit: 6.6,
      carbsPerUnit: 0.0,
      fatPerUnit: 3.3,
      emoji: '🐠',
      alternateUnitsMultiplier: {
        'تکه (۳۰ گرم)': 1.0,
        'کف دست (۱۰۰ گرم)': 3.3,
        'فیله کامل (۲۰۰ گرم)': 6.6,
      },
    ),
    FoodBankUnitItem(
      id: 'p_lentil_dish',
      category: 'پروتئین و بدنسازی 🥩',
      title: 'عدسی پخته',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 24,
      proteinPerUnit: 1.6,
      carbsPerUnit: 3.8,
      fatPerUnit: 0.3,
      emoji: '🥣',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله': 6.0,
        'کاسه کامل': 12.0,
      },
    ),
    FoodBankUnitItem(
      id: 'p_beans_cooked',
      category: 'پروتئین و بدنسازی 🥩',
      title: 'خوراک لوبیا چیتی (پخته)',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 28,
      proteinPerUnit: 1.7,
      carbsPerUnit: 4.5,
      fatPerUnit: 0.4,
      emoji: '🫘',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله': 6.0,
        'کاسه کامل': 12.0,
      },
    ),
    FoodBankUnitItem(
      id: 'p_chickpea',
      category: 'پروتئین و بدنسازی 🥩',
      title: 'نخود پخته (نخودآب / آبگوشتی)',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 27,
      proteinPerUnit: 1.5,
      carbsPerUnit: 4.4,
      fatPerUnit: 0.4,
      emoji: '🍲',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله': 6.0,
        'کاسه': 11.0,
      },
    ),
    FoodBankUnitItem(
      id: 'p_whey_scoop',
      category: 'پروتئین و بدنسازی 🥩',
      title: 'پودر پروتئین وی (Whey)',
      baseUnitName: 'قاشق غذاخوری (۱۰ گرم)',
      caloriesPerUnit: 40,
      proteinPerUnit: 8.0,
      carbsPerUnit: 1.0,
      fatPerUnit: 0.5,
      emoji: '💪',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری (۱۰ گرم)': 1.0,
        'اسکوپ کامل (۳۰ گرم)': 3.0,
      },
    ),
    FoodBankUnitItem(
      id: 'p_potato_boiled',
      category: 'پروتئین و بدنسازی 🥩',
      title: 'سیب‌زمینی آب‌پز یا تنوری',
      baseUnitName: 'عدد کوچک (۵۰ گرم)',
      caloriesPerUnit: 44,
      proteinPerUnit: 1.0,
      carbsPerUnit: 10.0,
      fatPerUnit: 0.1,
      emoji: '🥔',
      alternateUnitsMultiplier: {
        'عدد کوچک (۵۰ گرم)': 1.0,
        'عدد متوسط (۱۰۰ گرم)': 2.0,
        'عدد بزرگ (۱۸۰ گرم)': 3.6,
      },
    ),

    // --- غذاهای ایرانی و پلو 🍛 ---
    FoodBankUnitItem(
      id: 'ir_white_rice',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'برنج سفید پخته (کته یا آبکش کم‌روغن)',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 32,
      proteinPerUnit: 0.6,
      carbsPerUnit: 6.8,
      fatPerUnit: 0.3,
      emoji: '🍚',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'کفگیر (۵ قاشق)': 5.0,
        'بشقاب متوسط (۸ قاشق)': 8.0,
        'پرس کامل (۱۲ قاشق)': 12.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ir_adas_polo',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'عدس‌پلو یا لوبیاپلو',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 38,
      proteinPerUnit: 1.3,
      carbsPerUnit: 6.5,
      fatPerUnit: 0.8,
      emoji: '🍛',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'کفگیر (۵ قاشق)': 5.0,
        'بشقاب (۸ قاشق)': 8.0,
        'پرس کامل (۱۲ قاشق)': 12.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ir_zereshk_polo',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'زرشک‌پلو یا باقالی‌پلو',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 36,
      proteinPerUnit: 0.8,
      carbsPerUnit: 6.9,
      fatPerUnit: 0.6,
      emoji: '🍚',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'کفگیر (۵ قاشق)': 5.0,
        'بشقاب (۸ قاشق)': 8.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ir_makaroni',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'ماکارونی و پاستا با سس گوشت یا سویا',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 42,
      proteinPerUnit: 1.8,
      carbsPerUnit: 6.2,
      fatPerUnit: 1.2,
      emoji: '🍝',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله': 5.0,
        'بشقاب (۸ قاشق)': 8.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ir_kabab_koobideh',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'کباب کوبیده',
      baseUnitName: 'تکه (یک‌چهارم سیخ)',
      caloriesPerUnit: 68,
      proteinPerUnit: 4.8,
      carbsPerUnit: 0.5,
      fatPerUnit: 5.2,
      emoji: '🍢',
      alternateUnitsMultiplier: {
        'تکه (یک‌چهارم سیخ)': 1.0,
        'نصف سیخ': 2.0,
        'سیخ کامل': 4.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ir_joojeh_kabab',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'جوجه‌کباب زعفرانی',
      baseUnitName: 'تکه (۱ جوجه روی سیخ)',
      caloriesPerUnit: 45,
      proteinPerUnit: 7.5,
      carbsPerUnit: 0.2,
      fatPerUnit: 1.5,
      emoji: '🍢',
      alternateUnitsMultiplier: {
        'تکه (۱ جوجه روی سیخ)': 1.0,
        'نصف سیخ (۳ تکه)': 3.0,
        'سیخ کامل (۶ تکه)': 6.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ir_ghormeh_sabzi',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'خورشت قورمه‌سبزی',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 35,
      proteinPerUnit: 1.8,
      carbsPerUnit: 1.6,
      fatPerUnit: 2.4,
      emoji: '🍲',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله (۵ قاشق)': 5.0,
        'کاسه خورشت (۸ قاشق)': 8.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ir_gheymeh',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'خورشت قیمه (با لپه و گوشت)',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 34,
      proteinPerUnit: 1.9,
      carbsPerUnit: 2.5,
      fatPerUnit: 1.8,
      emoji: '🍲',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله (۵ قاشق)': 5.0,
        'کاسه خورشت (۸ قاشق)': 8.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ir_fesenjan',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'خورشت فسنجان (گردو و رب انار)',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 58,
      proteinPerUnit: 2.2,
      carbsPerUnit: 2.8,
      fatPerUnit: 4.4,
      emoji: '🥘',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله (۴ قاشق)': 4.0,
        'کاسه (۷ قاشق)': 7.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ir_abgoosht',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'آبگوشت و دیزی (گوشت و نخود کوبیده)',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 40,
      proteinPerUnit: 2.6,
      carbsPerUnit: 2.8,
      fatPerUnit: 2.1,
      emoji: '🏺',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله': 6.0,
        'پرس کامل دیزی': 12.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ir_ash_reshteh',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'آش رشته یا آش دوغ',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 26,
      proteinPerUnit: 1.1,
      carbsPerUnit: 4.1,
      fatPerUnit: 0.6,
      emoji: '🍜',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله': 6.0,
        'کاسه کامل': 12.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ir_kotlet_kuku',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'کتلت گوشت یا کوکو سبزی / سیب‌زمینی',
      baseUnitName: 'عدد متوسط',
      caloriesPerUnit: 135,
      proteinPerUnit: 6.5,
      carbsPerUnit: 9.0,
      fatPerUnit: 8.2,
      emoji: '🧆',
      alternateUnitsMultiplier: {
        'نصف عدد': 0.5,
        'عدد متوسط': 1.0,
        'بشقاب (۳ عدد)': 3.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ir_mirza_ghasemi',
      category: 'غذاهای ایرانی و پلو 🍛',
      title: 'میرزاقاسمی یا کشک بادمجان',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 38,
      proteinPerUnit: 1.5,
      carbsPerUnit: 2.6,
      fatPerUnit: 2.5,
      emoji: '🍆',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله': 5.0,
        'بشقاب کامل': 9.0,
      },
    ),

    // --- نان و صبحانه 🍳 ---
    FoodBankUnitItem(
      id: 'br_sangak',
      category: 'نان و صبحانه 🍳',
      title: 'نان سنگک سنتی',
      baseUnitName: 'کف دست',
      caloriesPerUnit: 75,
      proteinPerUnit: 2.6,
      carbsPerUnit: 15.0,
      fatPerUnit: 0.5,
      emoji: '🫓',
      alternateUnitsMultiplier: {
        'کف دست': 1.0,
        'برش بزرگ (۲ کف دست)': 2.0,
        'نصف نان سنگک': 5.0,
      },
    ),
    FoodBankUnitItem(
      id: 'br_barbari',
      category: 'نان و صبحانه 🍳',
      title: 'نان بربری',
      baseUnitName: 'کف دست',
      caloriesPerUnit: 82,
      proteinPerUnit: 2.5,
      carbsPerUnit: 16.5,
      fatPerUnit: 0.6,
      emoji: '🥖',
      alternateUnitsMultiplier: {'کف دست': 1.0, 'تکه بزرگ': 2.0},
    ),
    FoodBankUnitItem(
      id: 'br_lavash_taftoon',
      category: 'نان و صبحانه 🍳',
      title: 'نان لواش یا تافتون',
      baseUnitName: 'کف دست',
      caloriesPerUnit: 35,
      proteinPerUnit: 1.1,
      carbsPerUnit: 7.2,
      fatPerUnit: 0.2,
      emoji: '🫓',
      alternateUnitsMultiplier: {'کف دست': 1.0, 'نان کامل لواش': 4.0},
    ),
    FoodBankUnitItem(
      id: 'br_toast_bread',
      category: 'نان و صبحانه 🍳',
      title: 'نان تست (سبوس‌دار یا سفید)',
      baseUnitName: 'برش (۱ ورق)',
      caloriesPerUnit: 72,
      proteinPerUnit: 2.8,
      carbsPerUnit: 13.5,
      fatPerUnit: 0.9,
      emoji: '🍞',
      alternateUnitsMultiplier: {'برش (۱ ورق)': 1.0, 'جفت (۲ ورق)': 2.0},
    ),
    FoodBankUnitItem(
      id: 'br_white_cheese',
      category: 'نان و صبحانه 🍳',
      title: 'پنیر سفید ایرانی',
      baseUnitName: 'قوطی کبریت (۳۰ گرم)',
      caloriesPerUnit: 75,
      proteinPerUnit: 4.8,
      carbsPerUnit: 1.0,
      fatPerUnit: 5.8,
      emoji: '🧀',
      alternateUnitsMultiplier: {
        'قاشق مرباخوری (۱۰ گرم)': 0.35,
        'قوطی کبریت (۳۰ گرم)': 1.0,
      },
    ),
    FoodBankUnitItem(
      id: 'br_dushab_syrup',
      category: 'نان و صبحانه 🍳',
      title: 'شیره انگور یا شیره خرما',
      baseUnitName: 'قاشق مرباخوری',
      caloriesPerUnit: 22,
      proteinPerUnit: 0.1,
      carbsPerUnit: 5.4,
      fatPerUnit: 0.0,
      emoji: '🍯',
      alternateUnitsMultiplier: {
        'قاشق مرباخوری': 1.0,
        'قاشق غذاخوری': 3.0,
        'پیاله کوچک': 9.0,
      },
    ),
    FoodBankUnitItem(
      id: 'br_ardeh',
      category: 'نان و صبحانه 🍳',
      title: 'ارده کنجد خالص',
      baseUnitName: 'قاشق مرباخوری',
      caloriesPerUnit: 32,
      proteinPerUnit: 0.9,
      carbsPerUnit: 1.1,
      fatPerUnit: 2.8,
      emoji: '🥣',
      alternateUnitsMultiplier: {
        'قاشق مرباخوری': 1.0,
        'قاشق غذاخوری': 3.0,
      },
    ),
    FoodBankUnitItem(
      id: 'br_honey_jam',
      category: 'نان و صبحانه 🍳',
      title: 'عسل طبیعی یا مربا',
      baseUnitName: 'قاشق مرباخوری',
      caloriesPerUnit: 21,
      proteinPerUnit: 0.0,
      carbsPerUnit: 5.6,
      fatPerUnit: 0.0,
      emoji: '🍯',
      alternateUnitsMultiplier: {
        'قاشق مرباخوری': 1.0,
        'قاشق غذاخوری': 3.0,
      },
    ),
    FoodBankUnitItem(
      id: 'br_peanut_butter',
      category: 'نان و صبحانه 🍳',
      title: 'کره بادام‌زمینی',
      baseUnitName: 'قاشق مرباخوری',
      caloriesPerUnit: 31,
      proteinPerUnit: 1.3,
      carbsPerUnit: 1.0,
      fatPerUnit: 2.6,
      emoji: '🥜',
      alternateUnitsMultiplier: {
        'قاشق مرباخوری': 1.0,
        'قاشق غذاخوری': 3.0,
      },
    ),
    FoodBankUnitItem(
      id: 'br_butter_cream',
      category: 'نان و صبحانه 🍳',
      title: 'کره حیوانی یا خامه صبحانه',
      baseUnitName: 'قاشق مرباخوری (۵ گرم)',
      caloriesPerUnit: 36,
      proteinPerUnit: 0.1,
      carbsPerUnit: 0.1,
      fatPerUnit: 4.0,
      emoji: '🧈',
      alternateUnitsMultiplier: {
        'قاشق مرباخوری (۵ گرم)': 1.0,
        'قاشق غذاخوری (۱۵ گرم)': 3.0,
      },
    ),
    FoodBankUnitItem(
      id: 'br_oats',
      category: 'نان و صبحانه 🍳',
      title: 'جو دوسر پرک (اوتمیل)',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 35,
      proteinPerUnit: 1.2,
      carbsPerUnit: 6.0,
      fatPerUnit: 0.6,
      emoji: '🌾',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله (۵ قاشق)': 5.0,
        'کاسه کامل (۸ قاشق)': 8.0,
      },
    ),
    FoodBankUnitItem(
      id: 'br_omelette',
      category: 'نان و صبحانه 🍳',
      title: 'املت گوجه (پخته‌شده)',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 34,
      proteinPerUnit: 1.9,
      carbsPerUnit: 1.2,
      fatPerUnit: 2.4,
      emoji: '🍳',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'نصف ماهیتابه': 5.0,
        'بشقاب کامل': 8.0,
      },
    ),
    FoodBankUnitItem(
      id: 'br_yogurt',
      category: 'نان و صبحانه 🍳',
      title: 'ماست کم‌چرب یا ماست یونانی',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 18,
      proteinPerUnit: 1.5,
      carbsPerUnit: 1.6,
      fatPerUnit: 0.5,
      emoji: '🥛',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله (۶ قاشق)': 6.0,
        'کاسه (۱۰ قاشق)': 10.0,
      },
    ),

    // --- میوه و سبزیجات 🍎 ---
    FoodBankUnitItem(
      id: 'fr_apple',
      category: 'میوه و سبزیجات 🍎',
      title: 'سیب درختی تازه',
      baseUnitName: 'عدد متوسط',
      caloriesPerUnit: 75,
      proteinPerUnit: 0.4,
      carbsPerUnit: 19.0,
      fatPerUnit: 0.2,
      emoji: '🍎',
      alternateUnitsMultiplier: {'برش (قاچ)': 0.2, 'نصف عدد': 0.5, 'عدد متوسط': 1.0},
    ),
    FoodBankUnitItem(
      id: 'fr_banana',
      category: 'میوه و سبزیجات 🍎',
      title: 'موز رسیده',
      baseUnitName: 'عدد متوسط',
      caloriesPerUnit: 105,
      proteinPerUnit: 1.3,
      carbsPerUnit: 27.0,
      fatPerUnit: 0.4,
      emoji: '🍌',
      alternateUnitsMultiplier: {'نصف عدد': 0.5, 'عدد متوسط': 1.0},
    ),
    FoodBankUnitItem(
      id: 'fr_date',
      category: 'میوه و سبزیجات 🍎',
      title: 'خرما (مضافتی یا پیارم)',
      baseUnitName: 'عدد (۱ دانه)',
      caloriesPerUnit: 23,
      proteinPerUnit: 0.2,
      carbsPerUnit: 6.0,
      fatPerUnit: 0.0,
      emoji: '🌴',
      alternateUnitsMultiplier: {'عدد (۱ دانه)': 1.0, '۳ عدد': 3.0, '۵ عدد': 5.0},
    ),
    FoodBankUnitItem(
      id: 'fr_orange_tangerine',
      category: 'میوه و سبزیجات 🍎',
      title: 'پرتقال یا نارنگی',
      baseUnitName: 'عدد متوسط',
      caloriesPerUnit: 60,
      proteinPerUnit: 1.0,
      carbsPerUnit: 15.0,
      fatPerUnit: 0.2,
      emoji: '🍊',
      alternateUnitsMultiplier: {'نصف عدد': 0.5, 'عدد متوسط': 1.0},
    ),
    FoodBankUnitItem(
      id: 'fr_grapes',
      category: 'میوه و سبزیجات 🍎',
      title: 'انگور شیرین',
      baseUnitName: 'حبه (۱ دانه)',
      caloriesPerUnit: 3,
      proteinPerUnit: 0.0,
      carbsPerUnit: 0.8,
      fatPerUnit: 0.0,
      emoji: '🍇',
      alternateUnitsMultiplier: {
        'حبه (۱ دانه)': 1.0,
        'پیاله (۲۰ حبه)': 20.0,
        'خوشه متوسط (۴۰ حبه)': 40.0,
      },
    ),
    FoodBankUnitItem(
      id: 'fr_watermelon_melon',
      category: 'میوه و سبزیجات 🍎',
      title: 'هندوانه یا خربزه / طالبی',
      baseUnitName: 'برش (قاچ متوسط)',
      caloriesPerUnit: 45,
      proteinPerUnit: 0.9,
      carbsPerUnit: 11.0,
      fatPerUnit: 0.2,
      emoji: '🍉',
      alternateUnitsMultiplier: {
        'برش (قاچ متوسط)': 1.0,
        'کاسه خردشده': 2.0,
      },
    ),
    FoodBankUnitItem(
      id: 'fr_cucumber_tomato',
      category: 'میوه و سبزیجات 🍎',
      title: 'خیار، گوجه یا سالاد فصل (بدون سس چرب)',
      baseUnitName: 'عدد متوسط',
      caloriesPerUnit: 18,
      proteinPerUnit: 0.8,
      carbsPerUnit: 3.8,
      fatPerUnit: 0.1,
      emoji: '🥗',
      alternateUnitsMultiplier: {
        'عدد متوسط': 1.0,
        'پیاله سالاد': 2.0,
        'بشقاب سالاد': 4.0,
      },
    ),

    // --- آجیل و خشکبار 🥜 ---
    FoodBankUnitItem(
      id: 'nt_walnut',
      category: 'آجیل و خشکبار 🥜',
      title: 'گردو (مغز گردوی کامل)',
      baseUnitName: 'عدد کامل',
      caloriesPerUnit: 26,
      proteinPerUnit: 0.6,
      carbsPerUnit: 0.5,
      fatPerUnit: 2.6,
      emoji: '🌰',
      alternateUnitsMultiplier: {
        'نصف گردو': 0.5,
        'عدد کامل': 1.0,
        'مشت کوچک (۵ عدد)': 5.0,
      },
    ),
    FoodBankUnitItem(
      id: 'nt_almond',
      category: 'آجیل و خشکبار 🥜',
      title: 'بادام درختی (خام یا بوداده)',
      baseUnitName: 'عدد (۱ دانه)',
      caloriesPerUnit: 7,
      proteinPerUnit: 0.3,
      carbsPerUnit: 0.3,
      fatPerUnit: 0.6,
      emoji: '🌰',
      alternateUnitsMultiplier: {'عدد (۱ دانه)': 1.0, 'قاشق غذاخوری (۱۰ عدد)': 10.0, 'مشت (۲۰ عدد)': 20.0},
    ),
    FoodBankUnitItem(
      id: 'nt_peanut',
      category: 'آجیل و خشکبار 🥜',
      title: 'بادام زمینی (خام یا بوداده)',
      baseUnitName: 'عدد (۱ دانه)',
      caloriesPerUnit: 6,
      proteinPerUnit: 0.3,
      carbsPerUnit: 0.2,
      fatPerUnit: 0.5,
      emoji: '🥜',
      alternateUnitsMultiplier: {'عدد (۱ دانه)': 1.0, 'قاشق غذاخوری (۱۰ عدد)': 10.0, 'مشت (۲۰ عدد)': 20.0},
    ),
    FoodBankUnitItem(
      id: 'nt_pistachio',
      category: 'آجیل و خشکبار 🥜',
      title: 'پسته (خام یا شور)',
      baseUnitName: 'عدد (۱ دانه)',
      caloriesPerUnit: 4,
      proteinPerUnit: 0.2,
      carbsPerUnit: 0.2,
      fatPerUnit: 0.3,
      emoji: '🌰',
      alternateUnitsMultiplier: {'عدد (۱ دانه)': 1.0, 'مشت کوچک (۱۵ عدد)': 15.0, 'مشت بزرگ (۳۰ عدد)': 30.0},
    ),
    FoodBankUnitItem(
      id: 'nt_hazelnut',
      category: 'آجیل و خشکبار 🥜',
      title: 'فندق (خام یا بوداده)',
      baseUnitName: 'عدد (۱ دانه)',
      caloriesPerUnit: 9,
      proteinPerUnit: 0.2,
      carbsPerUnit: 0.2,
      fatPerUnit: 0.8,
      emoji: '🌰',
      alternateUnitsMultiplier: {'عدد (۱ دانه)': 1.0, 'مشت کوچک (۱۰ عدد)': 10.0, 'مشت بزرگ (۲۰ عدد)': 20.0},
    ),
    FoodBankUnitItem(
      id: 'nt_cashew',
      category: 'آجیل و خشکبار 🥜',
      title: 'بادام هندی (کاجو)',
      baseUnitName: 'عدد (۱ دانه)',
      caloriesPerUnit: 9,
      proteinPerUnit: 0.3,
      carbsPerUnit: 0.5,
      fatPerUnit: 0.7,
      emoji: '🥜',
      alternateUnitsMultiplier: {'عدد (۱ دانه)': 1.0, 'مشت کوچک (۱۰ عدد)': 10.0, 'مشت بزرگ (۲۰ عدد)': 20.0},
    ),
    FoodBankUnitItem(
      id: 'nt_mixed_nuts',
      category: 'آجیل و خشکبار 🥜',
      title: 'آجیل چهارمغز مخلوط',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 65,
      proteinPerUnit: 2.0,
      carbsPerUnit: 2.2,
      fatPerUnit: 5.5,
      emoji: '🥣',
      alternateUnitsMultiplier: {'قاشق غذاخوری': 1.0, 'مشت (۳ قاشق)': 3.0, 'پیاله (۵ قاشق)': 5.0},
    ),
    FoodBankUnitItem(
      id: 'sn_sponge_cake',
      category: 'تنقلات و دسر 🍫',
      title: 'کیک خانگی یا اسفنجی ساده',
      baseUnitName: 'برش متوسط (۵۰ گرم)',
      caloriesPerUnit: 165,
      proteinPerUnit: 3.0,
      carbsPerUnit: 24.0,
      fatPerUnit: 6.5,
      emoji: '🍰',
      alternateUnitsMultiplier: {'نصف برش': 0.5, 'برش متوسط (۵۰ گرم)': 1.0, 'برش بزرگ (۱۰۰ گرم)': 2.0},
    ),
    FoodBankUnitItem(
      id: 'sn_choco_cake',
      category: 'تنقلات و دسر 🍫',
      title: 'کیک شکلاتی یا خامه‌ای',
      baseUnitName: 'برش متوسط (۷۰ گرم)',
      caloriesPerUnit: 260,
      proteinPerUnit: 3.5,
      carbsPerUnit: 34.0,
      fatPerUnit: 12.5,
      emoji: '🎂',
      alternateUnitsMultiplier: {'نصف برش': 0.5, 'برش متوسط (۷۰ گرم)': 1.0, 'برش بزرگ': 1.5},
    ),
    FoodBankUnitItem(
      id: 'sn_dry_pastry',
      category: 'تنقلات و دسر 🍫',
      title: 'شیرینی خشک یا دانمارکی',
      baseUnitName: 'عدد متوسط',
      caloriesPerUnit: 145,
      proteinPerUnit: 2.2,
      carbsPerUnit: 19.0,
      fatPerUnit: 6.8,
      emoji: '🥐',
      alternateUnitsMultiplier: {'نصف عدد': 0.5, 'عدد متوسط': 1.0, '۲ عدد': 2.0},
    ),
    FoodBankUnitItem(
      id: 'sn_cream_pastry',
      category: 'تنقلات و دسر 🍫',
      title: 'شیرینی تر خامه‌ای (رولت / ناپلئونی)',
      baseUnitName: 'عدد متوسط',
      caloriesPerUnit: 240,
      proteinPerUnit: 3.0,
      carbsPerUnit: 27.0,
      fatPerUnit: 13.5,
      emoji: '🧁',
      alternateUnitsMultiplier: {'نصف عدد': 0.5, 'عدد متوسط': 1.0, '۲ عدد': 2.0},
    ),
    FoodBankUnitItem(
      id: 'sn_koloocheh',
      category: 'تنقلات و دسر 🍫',
      title: 'کلوچه یا کاپ‌کیک',
      baseUnitName: 'عدد (۱ دانه)',
      caloriesPerUnit: 210,
      proteinPerUnit: 3.2,
      carbsPerUnit: 32.0,
      fatPerUnit: 7.5,
      emoji: '🍪',
      alternateUnitsMultiplier: {'نصف عدد': 0.5, 'عدد (۱ دانه)': 1.0},
    ),
    FoodBankUnitItem(
      id: 'nt_raisins',
      category: 'آجیل و خشکبار 🥜',
      title: 'کشمش یا مویز',
      baseUnitName: 'قاشق مرباخوری',
      caloriesPerUnit: 15,
      proteinPerUnit: 0.1,
      carbsPerUnit: 3.8,
      fatPerUnit: 0.0,
      emoji: '🍇',
      alternateUnitsMultiplier: {
        'قاشق مرباخوری': 1.0,
        'قاشق غذاخوری': 3.0,
        'مشت': 6.0,
      },
    ),
    FoodBankUnitItem(
      id: 'nt_sunflower_seeds',
      category: 'آجیل و خشکبار 🥜',
      title: 'تخمه آفتابگردان، کدو یا ژاپنی',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 45,
      proteinPerUnit: 1.8,
      carbsPerUnit: 1.6,
      fatPerUnit: 3.9,
      emoji: '🌻',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'مشت': 2.5,
        'پیاله': 5.0,
      },
    ),

    // --- تنقلات و دسر 🍫 ---
    FoodBankUnitItem(
      id: 'sn_sugar_cube',
      category: 'تنقلات و دسر 🍫',
      title: 'قند یا شکر یا نبات',
      baseUnitName: 'حبه قند / قاشق مرباخوری',
      caloriesPerUnit: 12,
      proteinPerUnit: 0.0,
      carbsPerUnit: 3.0,
      fatPerUnit: 0.0,
      emoji: '🍬',
      alternateUnitsMultiplier: {
        'حبه قند / قاشق مرباخوری': 1.0,
        'قاشق غذاخوری شکر': 3.0,
      },
    ),
    FoodBankUnitItem(
      id: 'sn_chocolate',
      category: 'تنقلات و دسر 🍫',
      title: 'شکلات تلخ یا شیری',
      baseUnitName: 'تکه مربعی (۱ خانه)',
      caloriesPerUnit: 32,
      proteinPerUnit: 0.5,
      carbsPerUnit: 3.2,
      fatPerUnit: 2.0,
      emoji: '🍫',
      alternateUnitsMultiplier: {
        'تکه مربعی (۱ خانه)': 1.0,
        'نوار کوچک (۳ خانه)': 3.0,
      },
    ),
    FoodBankUnitItem(
      id: 'sn_biscuit_cake',
      category: 'تنقلات و دسر 🍫',
      title: 'بیسکوئیت ساقه‌طلایی، پتی‌بور یا کیک و کلوچه',
      baseUnitName: 'عدد (۱ دانه بیسکوئیت)',
      caloriesPerUnit: 52,
      proteinPerUnit: 0.9,
      carbsPerUnit: 8.5,
      fatPerUnit: 1.8,
      emoji: '🍪',
      alternateUnitsMultiplier: {
        'عدد (۱ دانه بیسکوئیت)': 1.0,
        'بسته کیک / کلوچه': 4.5,
      },
    ),
    FoodBankUnitItem(
      id: 'sn_chips_pofak',
      category: 'تنقلات و دسر 🍫',
      title: 'چیپس سیب‌زمینی یا پفک',
      baseUnitName: 'مشت کوچک (۱۰ برگ)',
      caloriesPerUnit: 80,
      proteinPerUnit: 1.0,
      carbsPerUnit: 8.0,
      fatPerUnit: 5.2,
      emoji: '🍟',
      alternateUnitsMultiplier: {
        'مشت کوچک (۱۰ برگ)': 1.0,
        'کاسه متوسط': 3.0,
        'بسته کامل': 6.0,
      },
    ),
    FoodBankUnitItem(
      id: 'sn_ice_cream',
      category: 'تنقلات و دسر 🍫',
      title: 'بستنی سنتی، قیفی یا لیوانی',
      baseUnitName: 'اسکوپ / قاشق بزرگ',
      caloriesPerUnit: 75,
      proteinPerUnit: 1.5,
      carbsPerUnit: 9.5,
      fatPerUnit: 3.8,
      emoji: '🍨',
      alternateUnitsMultiplier: {
        'اسکوپ / قاشق بزرگ': 1.0,
        'بستنی کامل': 3.0,
      },
    ),
    FoodBankUnitItem(
      id: 'sn_sholezard_ferni',
      category: 'تنقلات و دسر 🍫',
      title: 'شله‌زرد، شیربرنج، فرنی یا حلوا',
      baseUnitName: 'قاشق غذاخوری',
      caloriesPerUnit: 38,
      proteinPerUnit: 0.6,
      carbsPerUnit: 6.8,
      fatPerUnit: 1.0,
      emoji: '🍮',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری': 1.0,
        'پیاله (۵ قاشق)': 5.0,
        'کاسه (۸ قاشق)': 8.0,
      },
    ),

    // --- نوشیدنی و شیک ☕ ---
    FoodBankUnitItem(
      id: 'dr_milk',
      category: 'نوشیدنی و شیک ☕',
      title: 'شیر کم‌چرب یا معمولی',
      baseUnitName: 'لیوان',
      caloriesPerUnit: 115,
      proteinPerUnit: 8.0,
      carbsPerUnit: 12.0,
      fatPerUnit: 3.8,
      emoji: '🥛',
      alternateUnitsMultiplier: {
        'نصف لیوان (استکان)': 0.5,
        'لیوان': 1.0,
      },
    ),
    FoodBankUnitItem(
      id: 'dr_doogh',
      category: 'نوشیدنی و شیک ☕',
      title: 'دوغ سنتی یا کفیر',
      baseUnitName: 'لیوان',
      caloriesPerUnit: 55,
      proteinPerUnit: 3.2,
      carbsPerUnit: 4.5,
      fatPerUnit: 2.2,
      emoji: '🥛',
      alternateUnitsMultiplier: {'نصف لیوان': 0.5, 'لیوان': 1.0, 'بطری کوچک': 1.5},
    ),
    FoodBankUnitItem(
      id: 'dr_tea_coffee',
      category: 'نوشیدنی و شیک ☕',
      title: 'چای، قهوه اسپرسو یا چای سبز (بدون شکر)',
      baseUnitName: 'فنجان / استکان',
      caloriesPerUnit: 2,
      proteinPerUnit: 0.1,
      carbsPerUnit: 0.3,
      fatPerUnit: 0.0,
      emoji: '☕',
      alternateUnitsMultiplier: {'فنجان / استکان': 1.0, 'لیوان بزرگ (ماگ)': 2.0},
    ),
    FoodBankUnitItem(
      id: 'dr_juice_soda',
      category: 'نوشیدنی و شیک ☕',
      title: 'آبمیوه طبیعی یا نوشابه و دلستر',
      baseUnitName: 'لیوان',
      caloriesPerUnit: 110,
      proteinPerUnit: 0.5,
      carbsPerUnit: 27.0,
      fatPerUnit: 0.0,
      emoji: '🧃',
      alternateUnitsMultiplier: {'نصف لیوان': 0.5, 'لیوان': 1.0, 'قوطی کامل': 1.4},
    ),
    FoodBankUnitItem(
      id: 'dr_protein_majoon',
      category: 'نوشیدنی و شیک ☕',
      title: 'شیک پروتئین و معجون خانگی (شیر، موز، گردو و شیره انگور و شیره خرما)',
      baseUnitName: 'لیوان',
      caloriesPerUnit: 310,
      proteinPerUnit: 14.0,
      carbsPerUnit: 42.0,
      fatPerUnit: 9.5,
      emoji: '🥤',
      alternateUnitsMultiplier: {'نصف لیوان': 0.5, 'لیوان': 1.0},
    ),

    // --- فست‌فود و ساندویچ 🍕 ---
    FoodBankUnitItem(
      id: 'ff_pizza_slice',
      category: 'فست‌فود و ساندویچ 🍕',
      title: 'پیتزا (مخلوط، پپرونی یا مرغ و قارچ)',
      baseUnitName: 'برش (۱ اسلایس مثلثی)',
      caloriesPerUnit: 195,
      proteinPerUnit: 9.0,
      carbsPerUnit: 21.0,
      fatPerUnit: 8.5,
      emoji: '🍕',
      alternateUnitsMultiplier: {
        'برش (۱ اسلایس مثلثی)': 1.0,
        'نصف پیتزا (۴ برش)': 4.0,
        'پیتزای کامل (۸ برش)': 8.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ff_falafel',
      category: 'فست‌فود و ساندویچ 🍕',
      title: 'قرص فلافل یا سمبوسه',
      baseUnitName: 'عدد (۱ قرص فلافل)',
      caloriesPerUnit: 62,
      proteinPerUnit: 2.4,
      carbsPerUnit: 6.5,
      fatPerUnit: 3.1,
      emoji: '🧆',
      alternateUnitsMultiplier: {
        'عدد (۱ قرص فلافل)': 1.0,
        'ساندویچ کامل فلافل (۵ قرص + نان)': 6.5,
      },
    ),
    FoodBankUnitItem(
      id: 'ff_burger_sandwich',
      category: 'فست‌فود و ساندویچ 🍕',
      title: 'همبرگر، ساندویچ بندری یا هات‌داگ',
      baseUnitName: 'نصف ساندویچ',
      caloriesPerUnit: 280,
      proteinPerUnit: 13.0,
      carbsPerUnit: 26.0,
      fatPerUnit: 13.5,
      emoji: '🍔',
      alternateUnitsMultiplier: {
        'نصف ساندویچ': 1.0,
        'ساندویچ کامل': 2.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ff_french_fries',
      category: 'فست‌فود و ساندویچ 🍕',
      title: 'سیب‌زمینی سرخ‌کرده',
      baseUnitName: 'قاشق غذاخوری / ۱۰ خلال',
      caloriesPerUnit: 55,
      proteinPerUnit: 0.7,
      carbsPerUnit: 6.5,
      fatPerUnit: 3.0,
      emoji: '🍟',
      alternateUnitsMultiplier: {
        'قاشق غذاخوری / ۱۰ خلال': 1.0,
        'پیش‌دستی کوچک': 3.5,
        'پرس کامل': 7.0,
      },
    ),
    FoodBankUnitItem(
      id: 'ff_oil_sauce',
      category: 'فست‌فود و ساندویچ 🍕',
      title: 'روغن مایع، روغن زیتون یا سس مایونز',
      baseUnitName: 'قاشق مرباخوری',
      caloriesPerUnit: 40,
      proteinPerUnit: 0.0,
      carbsPerUnit: 0.1,
      fatPerUnit: 4.5,
      emoji: '🫒',
      alternateUnitsMultiplier: {
        'قاشق مرباخوری': 1.0,
        'قاشق غذاخوری': 3.0,
      },
    ),
  ];
}

class MealPlanSlot {
  final String mealType;
  final String title;
  final String ingredientsTip;
  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final String emoji;
  bool isEatenToday;

  MealPlanSlot({
    required this.mealType,
    required this.title,
    required this.ingredientsTip,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.emoji = '🍲',
    this.isEatenToday = false,
  });

  Map<String, dynamic> toJson() => {
    'mealType': mealType,
    'title': title,
    'ingredientsTip': ingredientsTip,
    'calories': calories,
    'proteinG': proteinG,
    'carbsG': carbsG,
    'fatG': fatG,
    'emoji': emoji,
    'isEatenToday': isEatenToday,
  };

  factory MealPlanSlot.fromJson(Map<String, dynamic> json) => MealPlanSlot(
    mealType: (json['mealType'] ?? '').toString(),
    title: (json['title'] ?? '').toString(),
    ingredientsTip: (json['ingredientsTip'] ?? '').toString(),
    calories: (json['calories'] as num?)?.toInt() ?? 0,
    proteinG: (json['proteinG'] as num?)?.toInt() ?? 0,
    carbsG: (json['carbsG'] as num?)?.toInt() ?? 0,
    fatG: (json['fatG'] as num?)?.toInt() ?? 0,
    emoji: (json['emoji'] ?? '🍲').toString(),
    isEatenToday: json['isEatenToday'] == true,
  );
}

class WorkoutExerciseStep {
  final String phase; // 'warmup' | 'main' | 'cooldown'
  final String phaseTitle;
  final String name;
  final int sets;
  final String repsOrDuration;
  final int targetRestSeconds;
  final String breathingGuide;
  final String coachNote;
  final String muscleGroup;

  WorkoutExerciseStep({
    required this.phase,
    required this.phaseTitle,
    required this.name,
    required this.sets,
    required this.repsOrDuration,
    required this.targetRestSeconds,
    required this.breathingGuide,
    required this.coachNote,
    required this.muscleGroup,
  });

  Map<String, dynamic> toJson() => {
    'phase': phase,
    'phaseTitle': phaseTitle,
    'name': name,
    'sets': sets,
    'repsOrDuration': repsOrDuration,
    'targetRestSeconds': targetRestSeconds,
    'breathingGuide': breathingGuide,
    'coachNote': coachNote,
    'muscleGroup': muscleGroup,
  };

  factory WorkoutExerciseStep.fromJson(Map<String, dynamic> json) =>
      WorkoutExerciseStep(
        phase: (json['phase'] ?? 'main').toString(),
        phaseTitle: (json['phaseTitle'] ?? 'ست‌های اصلی 💪').toString(),
        name: (json['name'] ?? '').toString(),
        sets: (json['sets'] as num?)?.toInt() ?? 3,
        repsOrDuration: (json['repsOrDuration'] ?? '۱۲ تکرار').toString(),
        targetRestSeconds: (json['targetRestSeconds'] as num?)?.toInt() ?? 60,
        breathingGuide:
            (json['breathingGuide'] ??
                    'دم در بخش منفی حرکت، بازدم عمیق موقع فشار 🌬️')
                .toString(),
        coachNote: (json['coachNote'] ?? '').toString(),
        muscleGroup: (json['muscleGroup'] ?? 'کل بدن').toString(),
      );
}

class BodyLogRecord {
  final String dateLabel;
  final double weightKg;
  final double bmi;
  final String note;

  BodyLogRecord({
    required this.dateLabel,
    required this.weightKg,
    required this.bmi,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
    'dateLabel': dateLabel,
    'weightKg': weightKg,
    'bmi': bmi,
    'note': note,
  };

  factory BodyLogRecord.fromJson(Map<String, dynamic> json) => BodyLogRecord(
    dateLabel: (json['dateLabel'] ?? '').toString(),
    weightKg: (json['weightKg'] as num?)?.toDouble() ?? 70.0,
    bmi: (json['bmi'] as num?)?.toDouble() ?? 22.0,
    note: (json['note'] ?? '').toString(),
  );
}

class ChatMessageModel {
  final String id;
  final bool isUser;
  final String text;
  final String timeLabel;
  final int estimatedTokens;
  final int estimatedCoins;

  ChatMessageModel({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timeLabel,
    this.estimatedTokens = 0,
    this.estimatedCoins = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'isUser': isUser,
    'text': text,
    'timeLabel': timeLabel,
    'estimatedTokens': estimatedTokens,
    'estimatedCoins': estimatedCoins,
  };

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) =>
      ChatMessageModel(
        id: (json['id'] ?? '').toString(),
        isUser: json['isUser'] == true,
        text: (json['text'] ?? '').toString(),
        timeLabel: (json['timeLabel'] ?? '').toString(),
        estimatedTokens: (json['estimatedTokens'] as num?)?.toInt() ?? 0,
        estimatedCoins: (json['estimatedCoins'] as num?)?.toInt() ?? 0,
      );
}

// ============================================================================
// 5. OFFLINE EARTH BURN EASTER EGG DIALOG (PURE BLACK #000000)
// ============================================================================

Future<void> showEarthBurnOfflineDialog(BuildContext context) async {
  await showDialog(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(0.92),
    builder: (ctx) => const EarthBurnOfflineDialog(),
  );
}

class EarthBurnOfflineDialog extends StatefulWidget {
  const EarthBurnOfflineDialog({super.key});

  @override
  State<EarthBurnOfflineDialog> createState() => _EarthBurnOfflineDialogState();
}

class _EarthBurnOfflineDialogState extends State<EarthBurnOfflineDialog>
    with SingleTickerProviderStateMixin {
  VideoPlayerController? _videoController;
  bool _videoReady = false;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _initEarthBurnVideo();
  }

  Future<void> _initEarthBurnVideo() async {
    for (final assetPath in ['assets/earth_burn.mp4', 'earth_burn.mp4']) {
      try {
        final controller = VideoPlayerController.asset(assetPath);
        await controller.initialize();
        await controller.setLooping(true);
        await controller.setVolume(1.0);
        await controller.play();
        if (mounted) {
          setState(() {
            _videoController = controller;
            _videoReady = true;
          });
        }
        return;
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) { 
    return Dialog(
      backgroundColor: Colors.black,
      surfaceTintColor: Colors.black,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: const BorderSide(color: Color(0xFF331100), width: 1.5),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(26),
        ),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 210,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(18),
              ),
              clipBehavior: Clip.antiAlias,
              child: _videoReady && _videoController != null
                  ? Center(
                      child: AspectRatio(
                        aspectRatio: _videoController!.value.aspectRatio,
                        child: VideoPlayer(_videoController!),
                      ),
                    )
                  : const Center(
                      child: SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Color(0xFFFF5722),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            const Text(
              'کره زمین نابود شد! ☄️🌍🔥',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFFF6B35),
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'عزیز من چون دسترسی به کره زمین (اینترنت) نداری، کل کره زمین نابود شد! 😂🤦‍♂️\n\n'
              'بخش‌های آفلاین مثل ثبت کالری، لیوان آب، بانک خوراکی‌ها و پلیر باشگاه رو می‌تونی همین الان بدون نت استفاده کنی؛ ولی برای هوش مصنوعی اول نتت رو وصل کن تا زمین رو نجات بدیم! 🚀✨',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: bmTextColor,
                fontSize: 14,
                height: 1.65,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF5722),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.public_off_rounded),
                label: const Text(
                  'حله رفیق، الان نتم رو وصل می‌کنم! 😂🔥',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 6. PRODUCTION CONTROLLER (ZERO DEMO DATA, 2-STEP AUTH, CLOUDFLARE KV & IAP)
// ============================================================================

class BodyModController extends ChangeNotifier {
  SharedPreferences? _prefs;

  bool isDarkMode = true;
  bool isLoadingAi = false;
  String deviceId = '';
  bool hasRequestedNotificationPerm = false;

  UserProfileModel profile = UserProfileModel();

  // بدون هیچ دیتای تستی در شروع! همه از صفر واقعی شروع می‌شوند
  int streakCount = 0;
  String lastCompletedStreakDate = '';
  int workoutStreakCount = 0;
  String lastCompletedWorkoutStreakDate = '';
  int todayWaterGlasses = 0;
  int targetWaterGlasses = 8;
  List<FoodLogItem> todayFoodLogs = [];
  List<FoodBankUnitItem> customUserFoods = [];

  // برنامه غذایی ۷ روزه از پیش نوشته نمی‌شود! فقط بعد از باز شدن قفل ۳ مرحله‌ای توسط هوش مصنوعی ساخته می‌شود
  static const List<String> weekDays = [
    'شنبه',
    'یکشنبه',
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
  ];
  int selectedDayIndex = 0;
  Map<String, List<MealPlanSlot>> weeklyMealPlan = {};

  // مراحل پلیر باشگاه
  List<WorkoutExerciseStep> workoutSteps = [];

  // تاریخچه لاگ بدن (بدون دیتای تستی)
  List<BodyLogRecord> bodyLogsHistory = [];

  // پیام‌های چت مربی
  List<ChatMessageModel> chatMessages = [];

  // کوتاهای زنده سرور کلودفلر
  int remainingLiteChatQuota = 3;
  int remainingFoodTextQuota = 3;
  int maxFoodTextQuota = 3;
  int remainingFoodPhotoQuota = 1;
  int maxFoodPhotoQuota = 1;
  int remainingMealPlanQuota = 1;
  int maxMealPlanQuota = 1;
  int remainingWorkoutPlanQuota = 1;
  int maxWorkoutPlanQuota = 1;
  int remainingCoachAnalysisQuota = 1;
  int maxCoachAnalysisQuota = 1;
  int maxLiteChatQuota = 3;
  int remainingFlashChatQuota = 3;
  int maxFlashChatQuota = 3;

  // کد تخفیف اعمال‌شده از کانال @bodymod_channel
  String appliedDiscountCode = '';
  int appliedDiscountPercent = 0;
  int discountedSubscriptionPriceToman = AppConfig.monthlySubscriptionPriceToman;

  // آمار زنده پنل محرمانه مدیرعامل (فقط وقتی profile.isAdmin == true باشد از سرور گرفته می‌شود)
  int adminTotalUsers = 0;
  int adminActiveSubscribers = 0;
  int adminTodayAiRequests = 0;
  int adminTotalDonationsToman = 0;
  int adminDonationsCount = 0;
  int adminTierBaseCount = 0;
  int adminTierMidCount = 0;
  int adminTierFlagshipCount = 0;
  int adminTierVipWhalesCount = 0;
  List<Map<String, dynamic>> adminUsersDirectory = [];

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>['email', 'profile'],
  );

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _loadFromLocalStorage();
    _ensureWorkoutStepsReady();
    if (profile.isLoggedIn && profile.userKey.isNotEmpty) {
      unawaited(refreshProfileFromCloudflare());
    }
  }

  void _loadFromLocalStorage() {
    final prefs = _prefs;
    if (prefs == null) return;

    isDarkMode = prefs.getBool('bm_dark_mode') ?? true;
    hasRequestedNotificationPerm =
        prefs.getBool('bm_notif_perm_asked_v2') ?? false;
      final savedCustomFoods = prefs.getString('bm_custom_ai_foods');
      if (savedCustomFoods != null && savedCustomFoods.isNotEmpty) {
        try {
          final decoded = jsonDecode(savedCustomFoods);
          if (decoded is List) {
            customAiFoods = decoded
                .where((e) => e is Map)
                .map((e) => Map.from(e as Map))
                .toList();
          }
        } catch (_) {}
      }
    AppConfig.useBodyCoinSystem =
        prefs.getBool('bm_use_bodycoin_system') ?? false;

    deviceId = prefs.getString('bm_device_id_v1') ?? '';
    BmNativeBridge.getHardwareDeviceId(prefs).then((v) { if (v.isNotEmpty) deviceId = v; });
    if (deviceId.isEmpty) {
      final rnd = math.Random();
      deviceId = 'dev_${DateTime.now().millisecondsSinceEpoch}_${rnd.nextInt(999999)}';
      prefs.setString('bm_device_id_v1', deviceId);
    }

    final rawProfile = prefs.getString('bm_user_profile_v82');
    if (rawProfile != null && rawProfile.isNotEmpty) {
      try {
        profile = UserProfileModel.fromJson(
          jsonDecode(rawProfile) as Map<String, dynamic>,
        );
        if (profile.birthDate.isNotEmpty) {
          _bmSavedBirthStr = profile.birthDate;
        }
        if (!profile.isAdmin && profile.hasActiveSubscription && profile.subscriptionExpiresAt > 0) {
          final remMs = profile.subscriptionExpiresAt - DateTime.now().millisecondsSinceEpoch;
          if (remMs <= 0) {
            profile.hasActiveSubscription = false;
            profile.isFreeTrial = false;
            profile.subscriptionDaysRemaining = 0;
          } else {
            profile.subscriptionDaysRemaining = (remMs / 86400000).ceil();
          }
        }
      } catch (_) {}
    }

    streakCount = prefs.getInt('bm_streak_count_v82') ?? 0;
    lastCompletedStreakDate = prefs.getString('bm_last_streak_date_v82') ?? '';
    workoutStreakCount = prefs.getInt('bm_workout_streak_count_v82') ?? 0;
    lastCompletedWorkoutStreakDate = prefs.getString('bm_last_workout_streak_date_v82') ?? '';
    todayWaterGlasses = prefs.getInt('bm_today_water_v82') ?? 0;
    targetWaterGlasses = prefs.getInt('bm_target_water_v82') ?? 8;
    final savedRef = prefs.getString('bm_applied_ref_code') ?? '';
    if (savedRef.isNotEmpty) {
      bmAppliedRefCode = savedRef;
      appliedDiscountCode = savedRef;
      appliedDiscountPercent = 30;
      discountedSubscriptionPriceToman = 349300;
    }

    final rawFoodLogs = prefs.getString('bm_today_food_logs_v82');
    if (rawFoodLogs != null && rawFoodLogs.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawFoodLogs) as List<dynamic>;
        todayFoodLogs = decoded
            .map((e) => FoodLogItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    final rawWeeklyPlan = prefs.getString('bm_weekly_meal_plan_v82');
    if (rawWeeklyPlan != null && rawWeeklyPlan.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawWeeklyPlan) as Map<String, dynamic>;
        weeklyMealPlan = decoded.map((day, list) {
          final items = (list as List<dynamic>)
              .map((e) => MealPlanSlot.fromJson(e as Map<String, dynamic>))
              .toList();
          return MapEntry(day, items);
        });
      } catch (_) {}
    }

    final rawBodyLogs = prefs.getString('bm_body_logs_v82');
    if (rawBodyLogs != null && rawBodyLogs.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawBodyLogs) as List<dynamic>;
        bodyLogsHistory = decoded
            .map((e) => BodyLogRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    final rawChats = prefs.getString('bm_chat_messages_v82');
    if (rawChats != null && rawChats.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawChats) as List<dynamic>;
        chatMessages = decoded
            .map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    if (chatMessages.isEmpty) {
      chatMessages = [
        ChatMessageModel(
          id: 'welcome_ai',
          isUser: false,
          text:
              'سلام قهرمان! 👋🔥 من مربی هوشمند اختصاصی تو توی BodyMod هستم.\n'
              'هر سوالی درباره تغذیه، جایگزینی غذاها، مکمل‌ها یا تکنیک حرکات داری بپرس!\n\n'
              '⚠️ رفیق فعلاً هوش مصنوعی ما کندذهن محسوب میشه 😂 فقط ۱۰ تا پیام قبلی رو یادش میمونه!',
          timeLabel: 'الان',
        ),
      ];
    }
  }

  void _ensureWorkoutStepsReady() {
    if (workoutSteps.isNotEmpty) return;
    final isHome = profile.workoutPlace != 'gym';
    workoutSteps = [
      WorkoutExerciseStep(
        phase: 'warmup',
        phaseTitle: 'فاز ۱: گرم کردن و فعال‌سازی مفاصل 🔥',
        name: 'چرخش مفاصل شانه، کمر و پروانه (Jumping Jacks)',
        sets: 2,
        repsOrDuration: '۹۰ ثانیه پیوسته',
        targetRestSeconds: 30,
        breathingGuide: 'دم عمیق از بینی، بازدم آرام از دهان 🌬️',
        coachNote:
            'هرگز با بدن سرد زیر وزنه نرو رفیق! مایع مفصلی باید گرم بشه تا آسیب نبینی.',
        muscleGroup: 'کل بدن و قلب و عروق',
      ),
      WorkoutExerciseStep(
        phase: 'warmup',
        phaseTitle: 'فاز ۱: گرم کردن و فعال‌سازی مفاصل 🔥',
        name: 'شنا سوئدی کنترل‌شده یا پلانک فعال',
        sets: 2,
        repsOrDuration: '۱۲ تکرار آرام',
        targetRestSeconds: 35,
        breathingGuide: 'پایین رفتن: دم | بالا آمدن: بازدم 🌬️',
        coachNote: 'شکمت رو منقبض نگه دار و اجازه نده گودی کمرت بیفته پایین.',
        muscleGroup: 'سینه، سرشانه و میان‌تنه',
      ),
      WorkoutExerciseStep(
        phase: 'main',
        phaseTitle: 'فاز ۲: ست‌های اصلی عضله‌سازی 💪',
        name: isHome
            ? 'پرس سینه یا سرشانه با دمبل (کنترل ۳ ثانیه‌ای)'
            : 'پرس سینه هالتر دست متوسط',
        sets: 4,
        repsOrDuration: '۱۰ تا ۱۲ تکرار',
        targetRestSeconds: 60,
        breathingGuide: 'پایین آوردن وزنه (۳ ثانیه): دم | پرس به بالا: بازدم قوی 💥',
        coachNote:
            'توی بالاترین نقطه ۱ ثانیه سینه و سرشانه رو منقبض کن! استراحت بین ۲۰ تا ۹۰ ثانیه طلاییه.',
        muscleGroup: 'سینه و سرشانه قدامی',
      ),
      WorkoutExerciseStep(
        phase: 'main',
        phaseTitle: 'فاز ۲: ست‌های اصلی عضله‌سازی 💪',
        name: isHome
            ? 'زیربغل دمبل تک‌خم (اره دمبل) برای پهنای پشت'
            : 'زیربغل سیم‌کش دست باز از جلو',
        sets: 4,
        repsOrDuration: '۱۲ تکرار هر دست',
        targetRestSeconds: 60,
        breathingGuide: 'کشیدن وزنه به سمت شکم: بازدم | باز کردن دست: دم 🌬️',
        coachNote:
            'با آرنجت وزنه رو بکش بالا نه با ساعدت؛ حس کن عضلات پشتت کامل جمع میشن!',
        muscleGroup: 'زیربغل و عضلات پشت',
      ),
      WorkoutExerciseStep(
        phase: 'main',
        phaseTitle: 'فاز ۲: ست‌های اصلی عضله‌سازی 💪',
        name: isHome
            ? 'اسکات بلغاری یا گابلت اسکات با دمبل'
            : 'اسکات پا هالتر یا پرس پا دستگاه',
        sets: 4,
        repsOrDuration: '۱۲ تا ۱۵ تکرار',
        targetRestSeconds: 75,
        breathingGuide: 'نشستن به پایین: دم عمیق | بلند شدن از پاشنه: بازدم 🦵',
        coachNote:
            'تمرین پا ترشح تستوسترون و چربی‌سوزی کل بدنت رو ۲ برابر می‌کنه!',
        muscleGroup: 'چهارسر ران و سرینی',
      ),
      WorkoutExerciseStep(
        phase: 'main',
        phaseTitle: 'فاز ۲: ست‌های اصلی عضله‌سازی 💪',
        name: 'جلوبازو دمبل تناوبی چرخشی + پشت‌بازو دیپ',
        sets: 3,
        repsOrDuration: '۱۲ تکرار سوپرست',
        targetRestSeconds: 50,
        breathingGuide: 'انقباض بازو: بازدم | پایین بردن آرام: دم 💪',
        coachNote:
            'آرنجت رو کنار پهلو قفل کن و از تاب دادن کمر خودداری کن رفیق!',
        muscleGroup: 'جلوبازو و پشت‌بازو',
      ),
      WorkoutExerciseStep(
        phase: 'cooldown',
        phaseTitle: 'فاز ۳: سرد کردن، کشش و ریکاوری ❄️',
        name: 'کشش ایستا عضلات سینه، سرشانه، همسترینگ و تنفس دیافراگمی',
        sets: 1,
        repsOrDuration: '۳ دقیقه کشش عمیق',
        targetRestSeconds: 20,
        breathingGuide: '۴ ثانیه دم، ۴ ثانیه حبس، ۶ ثانیه بازدم آرام 🧘‍♂️',
        coachNote:
            'سرد کردن باعث میشه اسید لاکتیک تخلیه بشه و فردا کوفتگی شدید نداشته باشی!',
        muscleGroup: 'ریکاوری سیستم عصبی و عضلانی',
      ),
    ];
  }

  int get todayCaloriesConsumed =>
      todayFoodLogs.fold(0, (sum, item) => sum + item.calories);

  int get todayProteinConsumed =>
      todayFoodLogs.fold(0, (sum, item) => sum + item.proteinG);

  int get todayCarbsConsumed =>
      todayFoodLogs.fold(0, (sum, item) => sum + item.carbsG);

  int get todayFatConsumed =>
      todayFoodLogs.fold(0, (sum, item) => sum + item.fatG);

  StreakVisualState get currentStreakState {
    final todayIso = DateTime.now().toIso8601String().split('T').first;
    if (lastCompletedStreakDate == todayIso ||
        todayFoodLogs.isNotEmpty ||
        todayWaterGlasses >= 1) {
      return StreakVisualState.redFire;
    }
    if (streakCount <= 0) {
      return StreakVisualState.deadSkull;
    }
    return StreakVisualState.blueFrozen;
  }

  StreakVisualState get currentWorkoutStreakState {
    final todayIso = DateTime.now().toIso8601String().split('T').first;
    if (lastCompletedWorkoutStreakDate == todayIso) {
      return StreakVisualState.redFire;
    }
    if (workoutStreakCount <= 0) {
      return StreakVisualState.deadSkull;
    }
    return StreakVisualState.blueFrozen;
  }

  String get workoutStreakEmoji {
    switch (currentWorkoutStreakState) {
      case StreakVisualState.redFire:
        return '🔥';
      case StreakVisualState.blueFrozen:
        return '💙';
      case StreakVisualState.deadSkull:
        return '💀';
    }
  }

  String get workoutStreakStatusMessage {
    if (currentWorkoutStreakState == StreakVisualState.redFire) {
      return 'آتیش استریک ورزشت شعله‌وره قهرمان! 🔥 کل تمرین امروزت رو انجام دادی و $workoutStreakCount روزه داری می‌ترکونی! 💪';
    }
    return 'رفیق استریک خوراکی با تمرین فرق میکنه 😉\nهروقت کل تمرین های امروزت رو انجام بدی، آتیش استریکت برای ورزش روشن میشه';
  }

  String get streakEmoji {
    switch (currentStreakState) {
      case StreakVisualState.redFire:
        return '🔥';
      case StreakVisualState.blueFrozen:
        return '💙';
      case StreakVisualState.deadSkull:
        return '💀';
    }
  }

  String get streakStatusMessage {
    switch (currentStreakState) {
      case StreakVisualState.redFire:
        return 'آتیشت شعله‌وره قهرمان! 🔥 امروزت رو ثبت کردی و $streakCount روزه پیوسته داری می‌ترکونی!';
      case StreakVisualState.blueFrozen:
        return 'هشدار یخ‌زدگی! 💙 آتیش $streakCount روزه‌ت به خاطر ثبت نکردن امروز آبی شده؛ یه خوراکی یا ۱ لیوان آب ثبت کن تا دوباره قرمز و داغ بشه! 🔥';
      case StreakVisualState.deadSkull:
        return 'آتیش استریکت هنوز خاموشه! 💀 همین الان اولین خوراکی یا لیوان آبت رو ثبت کن تا آتیش استریکت روشن بشه رفیق! 🔥';
    }
  }

  // قفل ۳ مرحله‌ای متصل به کلودفلر:
  // 1 = نیاز به ورود (گوگل یا شماره موبایل)
  // 2 = نیاز به تکمیل فرم ثبت‌نام (پرونده بدنی و حافظه مربی)
  // 3 = نیاز به فعال‌سازی اشتراک ۱ ماهه (مگر اینکه مدیرعامل باشد که کلودفلر باز می‌کند)
  // 0 = هر ۳ قفل باز شده!
  int get aiLockStage {
    if (!profile.isLoggedIn) return 1;
    if (!profile.isProfileCompleted) return 2;
    if (!profile.hasActiveSubscription && !profile.isAdmin) return 3;
    return 0;
  }

  Map<String, String> get _authHeaders {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (profile.sessionToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer ${profile.sessionToken}';
    }
    if (profile.userKey.isNotEmpty) {
      headers['X-User-ID'] = profile.userKey;
    }
    if (deviceId.isNotEmpty) {
      headers['X-Device-ID'] = deviceId;
    }
    return headers;
  }

  Future<void> saveAllToDisk() async {
    final prefs = _prefs;
    if (prefs == null) return;

    await prefs.setBool('bm_dark_mode', isDarkMode);
    await prefs.setBool('bm_notif_perm_asked_v2', hasRequestedNotificationPerm);
      await prefs.setString('bm_custom_ai_foods', jsonEncode(customAiFoods));
    await prefs.setBool('bm_use_bodycoin_system', AppConfig.useBodyCoinSystem);
    await prefs.setString('bm_user_profile_v82', jsonEncode(profile.toJson()));
    await prefs.setInt('bm_streak_count_v82', streakCount);
    await prefs.setString('bm_last_streak_date_v82', lastCompletedStreakDate);
    await prefs.setInt('bm_workout_streak_count_v82', workoutStreakCount);
    await prefs.setString('bm_last_workout_streak_date_v82', lastCompletedWorkoutStreakDate);
    await prefs.setInt('bm_today_water_v82', todayWaterGlasses);
    await prefs.setInt('bm_target_water_v82', targetWaterGlasses);

    await prefs.setString(
      'bm_today_food_logs_v82',
      jsonEncode(todayFoodLogs.map((e) => e.toJson()).toList()),
    );

    final serializedWeekly = weeklyMealPlan.map(
      (k, v) => MapEntry(k, v.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'bm_weekly_meal_plan_v82',
      jsonEncode(serializedWeekly),
    );

    await prefs.setString(
      'bm_body_logs_v82',
      jsonEncode(bodyLogsHistory.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'bm_chat_messages_v82',
      jsonEncode(chatMessages.map((e) => e.toJson()).toList()),
    );
  }

  void toggleThemeMode() {
    isDarkMode = !isDarkMode;
    bmIsDarkTheme = isDarkMode;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDarkMode ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: bmBgColor,
        systemNavigationBarIconBrightness: isDarkMode ? Brightness.light : Brightness.dark,
      ),
    );
    saveAllToDisk();
    notifyListeners();
  }

  void updateWaterGlasses(int delta) {
    todayWaterGlasses = (todayWaterGlasses + delta).clamp(0, 25);
    _checkAndUpgradeStreak();
    saveAllToDisk();
    notifyListeners();
  }

  void addFoodLog({
    required String title,
    required int calories,
    required int proteinG,
    required int carbsG,
    required int fatG,
    String emoji = '🍽️',
  }) {
    final now = TimeOfDay.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    todayFoodLogs.insert(
      0,
      FoodLogItem(
        id: 'fl_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        calories: calories,
        proteinG: proteinG,
        carbsG: carbsG,
        fatG: fatG,
        timeLabel: timeStr,
        emoji: emoji,
      ),
    );
    _checkAndUpgradeStreak();
    saveAllToDisk();
    notifyListeners();
  }

  void removeFoodLog(String id) {
    todayFoodLogs.removeWhere((e) => e.id == id);
    saveAllToDisk();
    notifyListeners();
  }

  void markMealSlotAsEaten(String dayName, int slotIndex) {
    final list = weeklyMealPlan[dayName];
    if (list == null || slotIndex < 0 || slotIndex >= list.length) return;
    final slot = list[slotIndex];
    slot.isEatenToday = true;
    addFoodLog(
      title: '${slot.mealType}: ${slot.title}',
      calories: slot.calories,
      proteinG: slot.proteinG,
      carbsG: slot.carbsG,
      fatG: slot.fatG,
      emoji: slot.emoji,
    );
  }

  Future<void> syncStreaksToCloud() async {
    if (!profile.isLoggedIn || profile.userKey.trim().isEmpty) return;
    try {
      final res = await http
          .post(
            Uri.parse('${AppConfig.serverBaseUrl}/api/user/streak'),
            headers: _authHeaders,
            body: jsonEncode({
              'streakCount': streakCount,
              'lastCompletedStreakDate': lastCompletedStreakDate,
              'workoutStreakCount': workoutStreakCount,
              'lastCompletedWorkoutStreakDate': lastCompletedWorkoutStreakDate,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        if (data is Map) {
          final sf = (data['streakCount'] as num?)?.toInt() ?? streakCount;
          final sfd = (data['lastCompletedStreakDate'] ?? '').toString();
          final sw = (data['workoutStreakCount'] as num?)?.toInt() ?? workoutStreakCount;
          final swd = (data['lastCompletedWorkoutStreakDate'] ?? '').toString();
          if (sf > streakCount) {
            streakCount = sf;
            if (sfd.isNotEmpty) lastCompletedStreakDate = sfd;
          }
          if (sw > workoutStreakCount) {
            workoutStreakCount = sw;
            if (swd.isNotEmpty) lastCompletedWorkoutStreakDate = swd;
          }
          await saveAllToDisk();
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  void _checkAndUpgradeStreak() {
    final todayIso = DateTime.now().toIso8601String().split('T').first;
    if ((todayFoodLogs.isNotEmpty || todayWaterGlasses >= 1) &&
        lastCompletedStreakDate != todayIso) {
      streakCount += 1;
      lastCompletedStreakDate = todayIso;
      unawaited(syncStreaksToCloud());
    }
  }

  void markTodayWorkoutCompleted() {
    final todayIso = DateTime.now().toIso8601String().split('T').first;
    if (lastCompletedWorkoutStreakDate != todayIso) {
      workoutStreakCount += 1;
      lastCompletedWorkoutStreakDate = todayIso;
      unawaited(syncStreaksToCloud());
    }
    saveAllToDisk();
    notifyListeners();
  }

  void addBodyMetricRecord({
    required double weightKg,
    String note = '',
  }) {
    profile.weightKg = weightKg;
    final record = BodyLogRecord(
      dateLabel: 'ثبت جدید (${DateTime.now().toIso8601String().split('T').first})',
      weightKg: weightKg,
      bmi: double.parse(profile.bmi.toStringAsFixed(1)),
      note: note.isEmpty ? 'بروزرسانی وزن هفتگی 💪' : note,
    );
    bodyLogsHistory.add(record);
    saveAllToDisk();
    notifyListeners();
  }

  // بررسی اتصال به اینترنت؛ در صورت قطعی، پاپ‌آپ مشکی سوختن کره زمین باز می‌شود! 🌍🔥
  Future<bool> ensureOnlineOrShowEarthBurn(BuildContext context) async {
    try {
      final pingRes = await http
          .get(Uri.parse('${AppConfig.serverBaseUrl}/api/health'))
          .timeout(const Duration(seconds: 6));
      if (pingRes.statusCode >= 200 && pingRes.statusCode < 500) {
        return true;
      }
    } catch (_) {}
    try {
      final result = await InternetAddress.lookup('server.matin-mohammadi.ir')
          .timeout(const Duration(seconds: 4));
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
    } catch (_) {}
    if (context.mounted) {
      await showEarthBurnOfflineDialog(context);
    }
    return false;
  }

  // درخواست مجوز نوتیفیکیشن اندروید ۱۳+ در بدو ورود
  List customAiFoods = [];

  Future syncCustomAiFoodsToCloud() async {
    if (profile.userKey.trim().isEmpty || profile.userKey == 'anonymous') return;
    try {
      await http
          .post(
            Uri.parse('${AppConfig.serverBaseUrl}/api/custom-foods'),
            headers: _authHeaders,
            body: jsonEncode({'foods': customAiFoods}),
          )
          .timeout(const Duration(seconds: 12));
    } catch (_) {}
  }

  Future fetchCustomAiFoodsFromCloud() async {
    if (profile.userKey.trim().isEmpty || profile.userKey == 'anonymous') return;
    try {
      final res = await http
          .get(
            Uri.parse('${AppConfig.serverBaseUrl}/api/custom-foods'),
            headers: _authHeaders,
          )
          .timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        if (data is Map && data['foods'] is List) {
          final cloudList = (data['foods'] as List)
              .where((e) => e is Map)
              .map((e) => Map.from(e as Map))
              .toList();
          if (cloudList.isNotEmpty) {
            final existingTitles = customAiFoods
                .map((e) => (e['title'] ?? '').toString().trim())
                .toSet();
            for (final item in cloudList) {
              final t = (item['title'] ?? '').toString().trim();
              if (t.isNotEmpty && !existingTitles.contains(t)) {
                customAiFoods.add(item);
                existingTitles.add(t);
              }
            }
            await saveAllToDisk();
            notifyListeners();
          }
        }
      }
    } catch (_) {}
  }

  Future saveCustomAiFood(Map food) async {
    final title = (food['title'] ?? '').toString().trim();
    if (title.isEmpty) return;
    customAiFoods.removeWhere(
      (e) => (e['title'] ?? '').toString().trim() == title,
    );
    customAiFoods.insert(0, {
      'title': title,
      'calories': (food['calories'] as num?)?.toInt() ?? 250,
      'proteinG': (food['proteinG'] as num?)?.toInt() ?? 10,
      'carbsG': (food['carbsG'] as num?)?.toInt() ?? 25,
      'fatG': (food['fatG'] as num?)?.toInt() ?? 8,
      'coachTip': (food['coachTip'] ?? '').toString(),
    });
    if (customAiFoods.length > 100) {
      customAiFoods = customAiFoods.sublist(0, 100);
    }
    await saveAllToDisk();
    notifyListeners();
    unawaited(syncCustomAiFoodsToCloud());
  }

  Future removeCustomAiFood(String title) async {
    customAiFoods.removeWhere(
      (e) => (e['title'] ?? '').toString().trim() == title.trim(),
    );
    await saveAllToDisk();
    notifyListeners();
    unawaited(syncCustomAiFoodsToCloud());
  }

  Future<void> requestAndroidNotificationPermission(
    BuildContext context, {
    bool forceDialog = false,
  }) async {
    try {
      if (!forceDialog && await Permission.notification.isGranted) {
        hasRequestedNotificationPerm = true;
        await saveAllToDisk();
        return;
      }
    } catch (_) {}
    if (hasRequestedNotificationPerm && !forceDialog) return;
    await Future.delayed(const Duration(milliseconds: 500));
    if (!context.mounted) return;
    hasRequestedNotificationPerm = true;
    await saveAllToDisk();
    final shouldAsk = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: BMColors.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: BMColors.neonCyan, width: 1.4),
        ),
        title: Row(
          children: [
            Text('🔔🔥 ', style: TextStyle(fontSize: 22)),
            Expanded(
              child: Text(
                'خوش اومدی به BodyMod رفیق!',
                style: TextStyle(
                  color: bmTextColor,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'اینجا قرار نیست ورزش کنی\nاینجا قراره بدنتو مود (Mod/اصلاح) کنی 💪😎\nراز سلامتی بی‌نهایت دست منه ✊\n\nبرای اینکه یادآور ساعت وعده‌های غذایی، روزهای تمرین و هشدار یخ زدن آتیش استریکت (💙🔥) رو از دست ندی، روی دکمه زیر بزن و توی پنجره اندروید گزینه Allow رو انتخاب کن! 🚀',
          style: TextStyle(
            color: bmTextColor,
            fontSize: 13.8,
            height: 1.6,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'بعداً یادم بنداز',
              style: TextStyle(color: bmTextSubColor),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: BMColors.neonCyan,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(Icons.notifications_active_rounded, size: 18),
            label: const Text(
              'فعال کردن اعلان‌ها (Allow)',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );

    if (shouldAsk == true) {
      try {
        PermissionStatus status = await Permission.notification.request();
        if (status.isGranted) {
          await triggerImmediateWelcomeNotification();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(duration: const Duration(seconds: 10), 
                content: Text('🔔 سیستم اطلاع‌رسانی بادی‌مود با موفقیت فعال شد رفیق! 🔥'),
              ),
            );
          }
        } else if (status.isPermanentlyDenied || status.isDenied) {
          // اگر قبلاً بسته شده بود یا اندروید پنجره رو باز نکرد، مستقیم صفحه مجوز اعلان برنامه در تنظیمات اندروید رو باز کن
          await openAppSettings();
        }
      } catch (_) {}
    }
  }

  Future<void> triggerImmediateWelcomeNotification() async {
    try {
      await AppConfig.nativeNotificationChannel.invokeMethod(
        'showImmediateNotification',
        {
          'title': 'بادی‌مود | BodyMod 🔔🔥',
          'body': 'سیستم اطلاع‌رسانی بادی‌مود با موفقیت فعال شد رفیق! از این به بعد یادآور وعده‌ها و استریک رو به موقع دریافت می‌کنی 💪',
        },
      );
    } catch (_) {}
  }

  // ==========================================================================
  // 2-STEP AUTHENTICATION FLOW (GOOGLE NATIVE OR BALE SAFIR OTP)
  // ==========================================================================

  Future<void> openTwoStepAuthModal(
    BuildContext context, {
    VoidCallback? onNavigateHome,
  }) async {
    final result = await bmShowResponsiveSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: bmCardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => TwoStepAuthBottomSheet(controller: this),
    );

    if (result != null && result['loggedIn'] == true && context.mounted) {
      final bool hasExisting = result['hasExistingProfile'] == true;
      if (hasExisting) {
        // اگر کلودفلر از قبل فرم این جیمیل/شماره رو داشت، پاپ‌آپ فرم باز نمیشه و مستقیم میره صفحه اول!
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(duration: const Duration(seconds: 10), 
            content: Text(
              'خوش برگشتی قهرمان! اطلاعات قبلیت از کلودفلر بازیابی شد 🔥💪',
            ),
          ),
        );
        onNavigateHome?.call();
      } else {
        // اگر اولین بارش بود و فرمی توی کلودفلر نداشت، پاپ‌آپ فرم ثبت‌نام باز میشه (با دکمه ضربدر برای بستن)
        await openRegistrationProfileFormPopup(context);
      }
    }
  }

  Future<void> openRegistrationProfileFormPopup(BuildContext context) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => RegistrationProfileFormDialog(controller: this),
    );
  }

  // مرحله الف-۱: ورود نیتیو با گوگل (GoogleSignIn Bottom-Sheet) + بررسی پرونده در کلودفلر
  Future<Map<String, dynamic>?> loginWithNativeGoogle(
    BuildContext context, {String referralCode = ''}
  ) async {
    final online = await ensureOnlineOrShowEarthBurn(context);
    if (!online) return null;

    try {
      try { await _googleSignIn.signOut(); } catch (_) {}
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) {
        return null;
      }

      final GoogleSignInAuthentication auth = await account.authentication;
      final uri = Uri.parse('${AppConfig.serverBaseUrl}/api/auth/google/native');
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              if (deviceId.isNotEmpty) 'X-Device-ID': deviceId,
            },
            body: jsonEncode({
              'id_token': auth.idToken,
              'access_token': auth.accessToken,
              'google_id': account.id,
              'email': account.email,
              'name': account.displayName ?? '',
              'photo_url': account.photoUrl ?? '',
              'deviceId': deviceId,
              if (referralCode.trim().isNotEmpty) 'referralCode': referralCode.trim(),
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 403 && context.mounted) {
        try { await _googleSignIn.signOut(); } catch (_) {}
        await bmCheckDeviceAccountLimit(context, account.email);
        return null;
      }
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data is Map<String, dynamic> && data['success'] == true) {
          _applyServerAuthData(data);
          await saveAllToDisk();
          notifyListeners();
          if (profile.isAdmin) {
            unawaited(fetchCeoAdminLiveStats());
          }
          return {
            'loggedIn': true,
            'hasExistingProfile': data['hasExistingProfile'] == true,
          };
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(duration: const Duration(seconds: 10), 
            content: Text('ورود با حساب گوگل انجام نشد؛ اینترنتت رو چک کن و دوباره بزن رفیق! 🔐'),
          ),
        );
      }
    }
    return null;
  }

  Future<Map<String, dynamic>?> _fallbackDirectGoogleEmailDialog(
    BuildContext context,
  ) async {
    final emailCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
          backgroundColor: BMColors.cardDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: BMColors.neonCyan),
          ),
          title: Text(
            'ورود با جیمیل (Google Account) 🔐',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5, color: bmTextColor),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'آدرس جیمیلت رو وارد کن تا مستقیم به سرور کلودفلر متصل بشی:',
                style: TextStyle(fontSize: 12.5, color: bmTextSubColor),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                style: TextStyle(color: bmTextColor),
                decoration: const InputDecoration(
                  labelText: 'آدرس جیمیل (مثلاً name@gmail.com)',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                style: TextStyle(color: bmTextColor),
                decoration: const InputDecoration(
                  labelText: 'نام شما (اختیاری)', hintText: 'رفیق ورزشکار', floatingLabelBehavior: FloatingLabelBehavior.always,
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('انصراف'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: BMColors.neonCyan,
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('ورود به حساب 🚀', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
    );

    if (confirmed == true && emailCtrl.text.trim().contains('@')) {
      final cleanEmail = emailCtrl.text.trim().toLowerCase();
      try {
        final uri = Uri.parse('${AppConfig.serverBaseUrl}/api/auth/google/native');
        final response = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'google_id': 'gid_${cleanEmail.hashCode.abs()}',
                'email': cleanEmail,
                'name': nameCtrl.text.trim(),
              }),
            )
            .timeout(const Duration(seconds: 12));
        if (response.statusCode == 200) {
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          if (data is Map<String, dynamic> && data['success'] == true) {
            _applyServerAuthData(data);
            await saveAllToDisk();
            notifyListeners();
            if (profile.isAdmin) {
              unawaited(fetchCeoAdminLiveStats());
            }
            return {
              'loggedIn': true,
              'hasExistingProfile': data['hasExistingProfile'] == true,
            };
          }
        }
      } catch (_) {}
    }
    return null;
  }

  String _lastOtpStatelessToken = '';

  // مرحله الف-۲: ارسال کد تایید ۴ رقمی به شماره موبایل (سفیر بله)
  Future<Map<String, dynamic>> sendPhoneOtp(
    BuildContext context,
    String rawPhone,
  ) async {
    final online = await ensureOnlineOrShowEarthBurn(context);
    if (!online) return {'ok': false, 'message': 'اتصال اینترنت برقرار نیست!'};

    final cleanPhone = AppConfig.normalizeDigits(rawPhone);
    try {
      final uri = Uri.parse('${AppConfig.serverBaseUrl}/api/auth/otp/send');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'phone': cleanPhone}),
          )
          .timeout(const Duration(seconds: 12));

      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (res.statusCode == 200 && data['success'] == true) {
        _lastOtpStatelessToken = (data['otpToken'] ?? '').toString();
        return {
          'ok': true,
          'message':
              (data['message'] ?? 'کد تایید ۴ رقمی توی بله برات ارسال شد! 📩')
                  .toString(),
        };
      }
      return {
        'ok': false,
        'message': (data['error'] ?? 'خطا در ارسال کد تایید').toString(),
      };
    } catch (_) {
      return {
        'ok': false,
        'message': 'خطا در ارتباط با سرور کلودفلر! دوباره امتحان کن رفیق 🙏',
      };
    }
  }

  // تایید کد ۴ رقمی موبایل و بررسی اینکه آیا فرم قبلی در کلودفلر دارد یا خیر
  Future<Map<String, dynamic>> verifyPhoneOtp(
    BuildContext context, {
    required String rawPhone,
    required String otpCode, String referralCode = '',
  }) async {
    final online = await ensureOnlineOrShowEarthBurn(context);
    if (!online) return {'ok': false, 'message': 'اتصال اینترنت برقرار نیست!'};

    final cleanPhone = AppConfig.normalizeDigits(rawPhone);
    final cleanCode = AppConfig.normalizeDigits(otpCode);
    try {
      final uri = Uri.parse('${AppConfig.serverBaseUrl}/api/auth/otp/verify');
      final res = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              if (deviceId.isNotEmpty) 'X-Device-ID': deviceId,
            },
            body: jsonEncode({
              'phone': cleanPhone,
              'code': cleanCode,
              'otpToken': _lastOtpStatelessToken,
              'deviceId': deviceId,
              if (referralCode.trim().isNotEmpty) 'referralCode': referralCode.trim(),
            }),
          )
          .timeout(const Duration(seconds: 12));

      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (res.statusCode == 403 && data is Map && data['deviceAccountLimit'] == true) {
        if (context.mounted) {
          await bmCheckDeviceAccountLimit(context, cleanPhone);
        }
        return {
          'ok': false,
          'message': (data['message'] ?? 'نمیتونی سر من کلاه بزاری 😂 فقط دوتا اکانت میتونی بسازی!').toString(),
        };
      }
      if (res.statusCode == 200 && data['success'] == true) {
        _applyServerAuthData(data);
        await saveAllToDisk();
        notifyListeners();
        if (profile.isAdmin) {
          unawaited(fetchCeoAdminLiveStats());
        }
        return {
          'ok': true,
          'hasExistingProfile': data['hasExistingProfile'] == true,
          'message': (data['message'] ?? 'ورود موفق! 🔥').toString(),
        };
      }
      return {
        'ok': false,
        'message': (data['message'] ?? data['error'] ?? 'کد واردشده معتبر نیست!').toString(),
      };
    } catch (_) {
      return {
        'ok': false,
        'message': 'خطا در بررسی کد تایید با سرور کلودفلر!',
      };
    }
  }

  void _applyServerAuthData(Map<String, dynamic> data) {
    final token = (data['token'] ?? profile.sessionToken).toString();
    final serverProfile = Map<String, dynamic>.from(
      data['profile'] as Map<String, dynamic>? ?? {},
    );
    final userObj = data['user'] as Map<String, dynamic>? ?? {};

    // اگر کاربر همین الان روی گوشی فرمش رو کامل کرده ولی سرور هنوز پروفایل پیش‌فرض/خالی برگردوند، اطلاعات لوکال رو خراب نکن!
    final bool localDone = profile.isProfileCompleted;
    final bool serverDone = serverProfile['isProfileCompleted'] == true;
    final Map<String, dynamic> merged = (localDone && !serverDone)
        ? {
            ...serverProfile,
            ...profile.toJson(),
            'isAdmin': serverProfile['isAdmin'] == true || profile.isAdmin,
            'hasActiveSubscription':
                serverProfile['hasActiveSubscription'] == true || profile.hasActiveSubscription,
            'subscriptionDaysRemaining': serverProfile['subscriptionExpiresAt'] != null
                ? (serverProfile['subscriptionDaysRemaining'] as num?)?.toInt() ?? 0
                : profile.subscriptionDaysRemaining,
            'subscriptionExpiresAt': serverProfile['subscriptionExpiresAt'] != null
                ? (serverProfile['subscriptionExpiresAt'] as num?)?.toInt() ?? 0
                : profile.subscriptionExpiresAt,
            'isFreeTrial':
                serverProfile['isFreeTrial'] == true || profile.isFreeTrial,
            'freeTrialClaimed':
                serverProfile['freeTrialClaimed'] == true || profile.freeTrialClaimed,
          }
        : {
            ...profile.toJson(),
            ...serverProfile,
          };

    profile = UserProfileModel.fromJson({
      ...merged,
      'sessionToken': token,
      'email': serverProfile['email'] ?? userObj['email'] ?? profile.email,
      'phone': serverProfile['phone'] ?? userObj['phone'] ?? profile.phone,
      'userKey':
          serverProfile['userKey'] ??
          userObj['email'] ??
          userObj['phone'] ??
          profile.userKey,
      'birthDate': (merged['birthDate'] ?? profile.birthDate).toString(),
      'isLoggedIn': true,
    });
    if (profile.birthDate.isNotEmpty) {
      _bmSavedBirthStr = profile.birthDate;
    }

    if (serverProfile['waterGoalGlasses'] != null) {
      targetWaterGlasses =
          (serverProfile['waterGoalGlasses'] as num).toInt().clamp(6, 25);
    }
    final srvAccId = (serverProfile['accountId'] ?? data['accountId'] ?? '').toString().trim();
    if (RegExp(r'^BM-\d{11}$').hasMatch(srvAccId)) {
      bmAccountIdGlobal = srvAccId;
    }
    bmIsAdminGlobal = profile.isAdmin;
    final srvFoodCnt = (serverProfile['streakCount'] as num?)?.toInt() ?? 0;
    final srvFoodDate = (serverProfile['lastCompletedStreakDate'] ?? '').toString();
    if (srvFoodCnt > streakCount || (lastCompletedStreakDate.isEmpty && srvFoodDate.isNotEmpty)) {
      streakCount = srvFoodCnt;
      lastCompletedStreakDate = srvFoodDate;
    }
    final srvWorkCnt = (serverProfile['workoutStreakCount'] as num?)?.toInt() ?? 0;
    final srvWorkDate = (serverProfile['lastCompletedWorkoutStreakDate'] ?? '').toString();
    if (srvWorkCnt > workoutStreakCount || (lastCompletedWorkoutStreakDate.isEmpty && srvWorkDate.isNotEmpty)) {
      workoutStreakCount = srvWorkCnt;
      lastCompletedWorkoutStreakDate = srvWorkDate;
    }
    if (profile.targetMuscles.isNotEmpty) {
      bmGlobalTargetMuscles = List<String>.from(profile.targetMuscles);
    }
    final srvWp = serverProfile['workoutPlan'];
    if (srvWp is Map) {
      if (srvWp['workout_calories'] != null) {
        bmWorkoutBurnKcal = int.tryParse(srvWp['workout_calories'].toString()) ?? bmWorkoutBurnKcal;
      }
      if (srvWp['surplus_snack'] != null && srvWp['surplus_snack'].toString().trim().isNotEmpty) {
        bmAiSurplusSnack = srvWp['surplus_snack'].toString().trim();
      }
      if (srvWp['weekly_plan'] is Map && (srvWp['weekly_plan'] as Map).isNotEmpty) {
        final wpMap = Map<String, dynamic>.from(srvWp['weekly_plan'] as Map);
        bmAiWeeklyWorkouts = {};
        for (final d in bmWorkoutWeekDays) {
          if (wpMap[d] is Map) {
            bmAiWeeklyWorkouts[d] = Map<String, dynamic>.from(wpMap[d] as Map);
          }
        }
        for (int i = 0; i < bmWorkoutWeekDays.length; i++) {
          final dObj = bmAiWeeklyWorkouts[bmWorkoutWeekDays[i]];
          if (dObj != null && dObj['is_rest'] != true && dObj['exercises'] is List && (dObj['exercises'] as List).isNotEmpty) {
            bmSelectedWorkoutDayIdx = i;
            bmAiCustomWorkouts = (dObj['exercises'] as List)
                .whereType()
                .map((e) => Map<String, String>.from(e.map((k, v) => MapEntry(k.toString(), v.toString()))))
                .toList();
            break;
          }
        }
      } else if (srvWp['exercises'] is List && (srvWp['exercises'] as List).isNotEmpty) {
        bmAiCustomWorkouts = (srvWp['exercises'] as List)
            .whereType()
            .map((e) => Map<String, String>.from(e.map((k, v) => MapEntry(k.toString(), v.toString()))))
            .toList();
      }
      SharedPreferences.getInstance().then((prefs) {
        if (bmAiWeeklyWorkouts.isNotEmpty) prefs.setString('bm_ai_weekly_workouts_v1', jsonEncode(bmAiWeeklyWorkouts));
        if (bmAiCustomWorkouts.isNotEmpty) prefs.setString('bm_ai_custom_workouts_v1', jsonEncode(bmAiCustomWorkouts));
        if (bmWorkoutBurnKcal > 0) prefs.setInt('bm_ai_workout_burn_kcal', bmWorkoutBurnKcal);
        if (bmAiSurplusSnack.isNotEmpty) prefs.setString('bm_ai_surplus_snack', bmAiSurplusSnack);
      });
    }
    _applyQuotasFromResponse(data['quotas']);
  }

  Future<String?> requestWeeklyBodyAnalysis(
    BuildContext context, {
    required double weightKg,
    double? heightCm,
    required String note,
  }) async {
    if (!profile.isAdmin && remainingCoachAnalysisQuota <= 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(duration: const Duration(seconds: 10), content: Text('سهمیه‌ت تموم شده رفیق 😉 (هفته‌ای ۱ بار)')),
        );
      }
      return null;
    }
    if (heightCm != null && heightCm >= 100 && heightCm <= 240) {
      profile.heightCm = heightCm;
    }
    addBodyMetricRecord(weightKg: weightKg, note: note);
    if (!profile.isLoggedIn) {
      return 'وزن و قدت ذخیره شد! برای تحلیل هوش مصنوعی اول وارد حسابت شو 🔐';
    }
    isLoadingAi = true;
    notifyListeners();
    try {
      final prompt =
          'ثبت تغییرات هفتگی کاربر: قد جدید ${profile.heightCm.toStringAsFixed(0)} سانتی‌متر، وزن جدید ${weightKg.toStringAsFixed(1)} کیلوگرم، BMI فعلی ${profile.bmi.toStringAsFixed(1)}. یادداشت کاربر: ${note.isEmpty ? "ندارد" : note}. لطفاً روند پیشرفت رو کوتاه، انگیزشی و علمی تحلیل کن و ۲ توصیه کاربردی برای هفته آینده بده.';
      final res = await http
          .post(
            Uri.parse('${AppConfig.serverBaseUrl}/api/ai/coach-analysis'),
            headers: _authHeaders,
            body: jsonEncode({
              'mode': 'coach_analysis',
              'model': 'gemini-3.5-flash-lite',
              'prompt': prompt,
              'message': prompt,
            }),
          )
          .timeout(const Duration(seconds: 25));
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (data is Map<String, dynamic>) {
        if (data['quotas'] != null) {
          _applyQuotasFromResponse(data['quotas']);
        } else if (res.statusCode == 200 && !profile.isAdmin) {
          bmMaybeShowRatingPopup();
          remainingCoachAnalysisQuota = 0;
        }
        if (res.statusCode == 200) {
          final reply = (data['reply'] ?? data['response'] ?? data['text'] ?? '').toString().trim();
          isLoadingAi = false;
          notifyListeners();
          return reply.isNotEmpty ? reply : 'تغییراتت ثبت و بررسی شد قهرمان! 💪📈';
        } else {
          final err = (data['error'] ?? 'سهمیه‌ت تموم شده رفیق 😉').toString();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration: const Duration(seconds: 10), content: Text(err)));
          }
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(duration: const Duration(seconds: 10), content: Text('خطا در ارتباط با هوش مصنوعی؛ تغییراتت ولی ذخیره شد! 📡')),
        );
      }
    }
    isLoadingAi = false;
    notifyListeners();
    return null;
  }

  void _applyQuotasFromResponse(dynamic quotasRaw) {
    bmIsAdminGlobal = profile.isAdmin;
    if (quotasRaw is Map<String, dynamic>) {
      int readRem(String key, int fallback) {
        final g = quotasRaw[key];
        if (g is Map<String, dynamic>) {
          final m = g['gemini-3.5-flash-lite'] ?? g['gemini-3.1-flash-lite'];
          if (m is Map<String, dynamic> && m['remaining'] != null) {
            return (m['remaining'] as num).toInt();
          }
        }
        return fallback;
      }
      int readMax(String key, int fallback) {
        final g = quotasRaw[key];
        if (g is Map<String, dynamic>) {
          final m = g['gemini-3.5-flash-lite'] ?? g['gemini-3.1-flash-lite'];
          if (m is Map<String, dynamic> && m['max'] != null) {
            return (m['max'] as num).toInt();
          }
        }
        return fallback;
      }
      remainingLiteChatQuota = readRem('chat_daily', remainingLiteChatQuota);
      maxLiteChatQuota = readMax('chat_daily', 3);
      remainingFoodTextQuota = readRem('food_text_weekly', remainingFoodTextQuota);
      maxFoodTextQuota = readMax('food_text_weekly', 3);
      remainingFoodPhotoQuota = readRem('food_photo_weekly', remainingFoodPhotoQuota);
      maxFoodPhotoQuota = readMax('food_photo_weekly', 1);
      remainingMealPlanQuota = readRem('plan_weekly', remainingMealPlanQuota);
      maxMealPlanQuota = readMax('plan_weekly', 1);
      remainingWorkoutPlanQuota = readRem('workout_weekly', remainingWorkoutPlanQuota);
      maxWorkoutPlanQuota = readMax('workout_weekly', 1);
      remainingCoachAnalysisQuota = readRem('coach_weekly', remainingCoachAnalysisQuota);
      maxCoachAnalysisQuota = readMax('coach_weekly', 1);
      bmRemainingWorkoutQuotaGlobal = remainingWorkoutPlanQuota;
    }
  }

  Future<void> refreshProfileFromCloudflare() async {
    if (!profile.isLoggedIn || profile.userKey.isEmpty) return;
    try {
      final uri = Uri.parse(
        '${AppConfig.serverBaseUrl}/api/user/profile?uid=${Uri.encodeComponent(profile.userKey)}',
      );
      final res = await http
          .get(uri, headers: _authHeaders)
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        if (data is Map<String, dynamic> && data['profile'] != null) {
          _applyServerAuthData(data);
          await saveAllToDisk();
          notifyListeners();
          if (profile.isAdmin) {
            unawaited(fetchCeoAdminLiveStats());
          }
        }
      }
    } catch (_) {}
  }

  Future<void> signOutAccount() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    profile = UserProfileModel();
    weeklyMealPlan = {};
    chatMessages = [];
    customAiFoods = [];
    todayFoodLogs = [];
    streakCount = 0;
    lastCompletedStreakDate = '';
    workoutStreakCount = 0;
    lastCompletedWorkoutStreakDate = '';
    bodyLogsHistory = [];
    bmAiCustomWorkouts = [];
    bmAiWeeklyWorkouts = {};
    bmSelectedWorkoutDayIdx = 0;
    bmGlobalTargetMuscles = ['کل بدن'];
    bmAccountIdGlobal = '';
    bmIsAdminGlobal = false;
    _ceoPanelPassword = '';
    adminFullStats = {};
    bmWorkoutQuotaWeekUsedGlobal = '';
    bmRemainingWorkoutQuotaGlobal = 1;
    bmWorkoutBurnKcal = 0;
    bmAiSurplusSnack = '';
    appliedDiscountCode = '';
    appliedDiscountPercent = 0;
    discountedSubscriptionPriceToman = AppConfig.monthlySubscriptionPriceToman;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('bm_ai_custom_workouts_v1');
      await prefs.remove('bm_ai_weekly_workouts_v1');
      await prefs.remove('bm_target_muscles_v1');
      await prefs.remove('bm_workout_quota_week_v1');
      await prefs.remove('bm_ai_workout_burn_kcal');
      await prefs.remove('bm_ai_surplus_snack');
    } catch (_) {}
    await saveAllToDisk();
    notifyListeners();
  }

  // ذخیره فرم پرونده بدنی + حافظه هوش مصنوعی در کلودفلر + فعال‌سازی ۳ روز اشتراک رایگان
  Future<bool> saveAndSyncBodyProfileForm(
    BuildContext context, {
    required String displayName,
    required String birthDate,
    required int age,
    required String gender,
    required double heightCm,
    required double weightKg,
    required double targetWeightKg,
    required String goal,
    required String workoutDaysPerWeek,
    required String workoutPlace,
    List<String> targetMuscles = const ['کل بدن'],
    required String budgetTier,
    required String supplementPreference,
    required String aiCoachMemory,
    String city = '',
  }) async {
    final bool noWorkout = goal == 'gain_bulk' || workoutDaysPerWeek == 'none';
    profile.displayName = displayName.trim().isEmpty
        ? 'رفیق ورزشکار'
        : displayName.trim();
    if (birthDate.trim().isNotEmpty) {
      profile.birthDate = birthDate.trim();
      _bmSavedBirthStr = profile.birthDate;
    }
    profile.age = age;
    profile.gender = gender;
    profile.heightCm = heightCm;
    profile.weightKg = weightKg;
    profile.targetWeightKg = targetWeightKg;
    profile.goal = goal;
    profile.workoutDaysPerWeek = goal == 'gain_bulk' ? 'none' : workoutDaysPerWeek;
    profile.workoutPlace = noWorkout ? 'none' : workoutPlace;
    profile.targetMuscles = noWorkout ? const [] : (targetMuscles.isEmpty ? const ['کل بدن'] : List<String>.from(targetMuscles));
    bmGlobalTargetMuscles = List<String>.from(profile.targetMuscles);
    bmGlobalDaysPerWeek = profile.workoutDaysPerWeek == 'none' ? 0 : (int.tryParse(profile.workoutDaysPerWeek.replaceAll(RegExp(r'[^0-9]'), '')) ?? 3);
    bmGlobalWeight = weightKg;
    bmGlobalHeight = heightCm;
    bmGlobalAge = age;
    bmGlobalGoal = AppConfig.goalLabel(goal);
    _prefs?.setStringList('bm_target_muscles_v1', bmGlobalTargetMuscles);
    profile.budgetTier = budgetTier;
    profile.supplementPreference = supplementPreference;
    profile.aiCoachMemory = aiCoachMemory.trim();
    profile.city = city.trim();
    profile.isProfileCompleted = true;

    // اعطای ۳ روز اشتراک رایگان برای اولین تکمیل فرم (در صورتی که قبلاً نگرفته باشد)
    if (!profile.isAdmin && !profile.hasActiveSubscription && !profile.freeTrialClaimed) {
      profile.freeTrialClaimed = true;
      profile.isFreeTrial = true;
      profile.hasActiveSubscription = true;
      profile.subscriptionTier = 'اشتراک رایگان ۳ روزه هدیه ثبت‌نام 🎁';
      profile.subscriptionDaysRemaining = 3;
      profile.subscriptionExpiresAt =
          DateTime.now().millisecondsSinceEpoch + (3 * 86400 * 1000);
    }

    _ensureWorkoutStepsReady();
    await saveAllToDisk();
    notifyListeners();

    if (profile.isLoggedIn) {
      try {
        final uri = Uri.parse('${AppConfig.serverBaseUrl}/api/user/profile');
        final res = await http
            .post(
              uri,
              headers: _authHeaders,
              body: jsonEncode({
                ...profile.toJson(),
                'deviceId': deviceId,
              }),
            )
            .timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          final data = jsonDecode(utf8.decode(res.bodyBytes));
          if (data is Map<String, dynamic> && data['profile'] != null) {
            _applyServerAuthData(data);
            await saveAllToDisk();
            notifyListeners();
          }
        }
      } catch (_) {}
    }
    return true;
  }

  // ==========================================================================
  // MARKET-READY IN-APP BILLING (SUBSCRIPTION 189K & REPEATABLE DONATIONS)
  // ==========================================================================

  Future<Map<String, dynamic>> applyChannelDiscountCode(
    BuildContext context,
    String rawCode,
  ) async {
    final online = await ensureOnlineOrShowEarthBurn(context);
    if (!online) return {'ok': false, 'message': 'اتصال اینترنت برقرار نیست!'};

    try {
      final uri = Uri.parse(
        '${AppConfig.serverBaseUrl}/api/billing/apply-discount',
      );
      final res = await http
          .post(
            uri,
            headers: _authHeaders,
            body: jsonEncode({'code': rawCode.trim()}),
          )
          .timeout(const Duration(seconds: 8));
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (res.statusCode == 200 && data['success'] == true) {
        appliedDiscountCode = (data['code'] ?? '').toString();
        appliedDiscountPercent = (data['percent'] as num?)?.toInt() ?? 0;
        discountedSubscriptionPriceToman =
            (data['finalPriceToman'] as num?)?.toInt() ??
            AppConfig.monthlySubscriptionPriceToman;
        notifyListeners();
        return {
          'ok': true,
          'message': (data['message'] ?? 'کد تخفیف اعمال شد! 🎉').toString(),
        };
      }
      return {
        'ok': false,
        'message': (data['message'] ?? data['error'] ?? 'کد تخفیف معتبر نیست!')
            .toString(),
      };
    } catch (_) {
      return {
        'ok': false,
        'message': 'خطا در بررسی کد تخفیف با سرور کلودفلر!',
      };
    }
  }

  // خرید یا تمدید اشتراک ۱ ماهه (۴۹۹ هزار تومان) در نسخه واقعی مارکت (کافه‌بازار / مایکت)
  // هیچ فعال‌سازی تستی و رایگان روی کلیک انجام نمی‌شود!
  Future<void> purchaseOrRenewMonthlySubscription(BuildContext context) async {
    if (!profile.isLoggedIn) {
      await openTwoStepAuthModal(context);
      return;
    }

    if (!profile.canPurchaseOrRenewSubscription) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(duration: const Duration(seconds: 10), 
          content: Text(
            'رفیق هنوز ${profile.subscriptionDaysRemaining} روز از اشتراکت باقی مونده! تمدید اشتراک فقط وقتی ۳ روز یا کمتر از اشتراکت باقی مونده باشه باز می‌شه و روزهای باقی‌مانده هم روی ۳۰ روز جدیدت جمع می‌شه 😍⏳',
          ),
        ),
      );
      return;
    }

    final online = await ensureOnlineOrShowEarthBurn(context);
    if (!online) return;

    final sku = appliedDiscountPercent > 0
        ? 'bodymod_sub_discount_$appliedDiscountPercent'
        : AppConfig.monthlySubscriptionSku;

    try {
      // فراخوانی پاپ‌آپ پرداخت درون‌برنامه‌ای نیتیو کافه‌بازار / مایکت
      final dynamic billingResult = await BmStoreBilling.purchase(
        sku: sku,
        payload: profile.userKey,
        consumeImmediately: true,
      );

      if (billingResult is Map &&
          billingResult['purchaseToken'] != null &&
          billingResult['purchaseToken'].toString().isNotEmpty) {
        final token = billingResult['purchaseToken'].toString();
        final market = (billingResult['market'] ?? 'market').toString();

        final uri = Uri.parse(
          '${AppConfig.serverBaseUrl}/api/billing/verify-subscription',
        );
        final res = await http
            .post(
              uri,
              headers: _authHeaders,
              body: jsonEncode({
                'purchaseToken': token,
                'sku': sku,
                'market': market,
                'discountCode': appliedDiscountCode,
              }),
            )
            .timeout(const Duration(seconds: 12));

        final data = jsonDecode(utf8.decode(res.bodyBytes));
        if (res.statusCode == 200 && data['success'] == true) {
          _applyServerAuthData(data);
          await saveAllToDisk();
          notifyListeners();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(duration: const Duration(seconds: 10), 
                content: Text(
                  (data['message'] ?? 'اشتراک ۱ ماهه با موفقیت فعال شد! 🔥💎')
                      .toString(),
                ),
              ),
            );
          }
          return;
        }
      }
    } catch (_) {
      // در صورتی که برنامه هنوز به درگاه مارکت متصل نشده یا مارکت روی گوشی باز نشود، اشتراک به هیچ وجه رایگان فعال نمی‌شود!
    }

    final bmSubErrUp = BmStoreBilling.lastError.toUpperCase();
    if (bmSubErrUp.contains('CANCEL') || bmSubErrUp.isEmpty) {
      return;
    }

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: BMColors.cardDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: BMColors.warningAmber),
          ),
          title: const Row(
            children: [
              Text('💳🔒 ', style: TextStyle(fontSize: 20)),
              Expanded(
                child: Text(
                  'درگاه پرداخت مارکت (کافه‌بازار / مایکت)',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5),
                ),
              ),
            ],
          ),
          content: Text(
            '${BmStoreBilling.lastError.isNotEmpty ? '${BmStoreBilling.lastError}\n\n' : ''}شتاب‌دهنده پرداخت برای شناسه محصول «$sku» (مبلغ: $discountedSubscriptionPriceToman تومان) فراخوانی شد.\n\n'
            'چون برنامه در حالت نسخه نهاییِ انتشار (Production) قرار دارد، اشتراک بدون دریافت توکن تایید پرداخت از کافه‌بازار یا مایکت فعال نمی‌شود تا کاملاً امن و آماده لانچ در مارکت باشد! 🚀✅',
            style: const TextStyle(fontSize: 13, height: 1.6),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: BMColors.neonCyan,
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'متوجه شدم 👌',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      );
    }
  }

  // خرید چندباره و نامحدود حمایت مالی (Consumable IAP: 10k, 50k, 100k, 500k, 1M Toman)
  Future<void> purchaseRepeatableDonation(
    BuildContext context, {
    required String sku,
    required int amountToman,
    required String label,
  }) async {
    final online = await ensureOnlineOrShowEarthBurn(context);
    if (!online) return;

    try {
      final dynamic billingResult = await BmStoreBilling.purchase(
        sku: sku,
        payload: profile.userKey,
        consumeImmediately: true, // قابلیت خرید چندباره و نامحدود (حتی ۱۰ بار پشت سر هم!)
      );

      if (billingResult is Map &&
          billingResult['purchaseToken'] != null &&
          billingResult['purchaseToken'].toString().isNotEmpty) {
        final token = billingResult['purchaseToken'].toString();
        final uri = Uri.parse(
          '${AppConfig.serverBaseUrl}/api/billing/verify-donation',
        );
        final res = await http
            .post(
              uri,
              headers: _authHeaders,
              body: jsonEncode({
                'sku': sku,
                'amountToman': amountToman,
                'purchaseToken': token,
              }),
            )
            .timeout(const Duration(seconds: 10));

        final data = jsonDecode(utf8.decode(res.bodyBytes));
        if (res.statusCode == 200 && data['success'] == true) {
          profile.totalDonatedToman += amountToman;
          profile.donationsCount += 1;
          await saveAllToDisk();
          notifyListeners();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(duration: const Duration(seconds: 10), 
                content: Text(
                  (data['message'] ?? 'دمت گرم بابت حمایتت رفیق! ❤️🔥')
                      .toString(),
                ),
              ),
            );
          }
          return;
        }
      }
    } catch (_) {}

    final bmDonErrUp = BmStoreBilling.lastError.toUpperCase();
    if (bmDonErrUp.contains('CANCEL') || bmDonErrUp.isEmpty) {
      return;
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(duration: const Duration(seconds: 10), 
          content: Text(
            'درخواست پرداخت مصرفی (چندباره) برای «$label» (کد محصول: $sku) به درگاه بازار/مایکت ارسال شد! ❤️🚀',
          ),
        ),
      );
    }
  }

  // ==========================================================================
  // AI ENGINE CALLS (CALORIE VISION, DIVERSE 7-DAY MEAL PLAN & COACH CHAT)
  // ==========================================================================

  Future<Map<String, dynamic>?> analyzeFoodWithAi(
    BuildContext context, {
    required String foodDescription,
    String? base64Image,
  }) async {
    if (aiLockStage != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: const Duration(seconds: 10), 
          content: Text(
            'رفیق اول قفل ۳ مرحله‌ای هوش مصنوعی (ورود ⬅️ فرم مشخصات ⬅️ اشتراک) رو باز کن! 🔐✨',
          ),
        ),
      );
      return null;
    }

    final online = await ensureOnlineOrShowEarthBurn(context);
    if (!online) return null;

    isLoadingAi = true;
    notifyListeners();

    try {
      final uri = Uri.parse('${AppConfig.serverBaseUrl}/api/ai/calorie');
      final response = await http
          .post(
            uri,
            headers: _authHeaders,
            body: jsonEncode({
              'foodQuery': foodDescription,
              'imageBase64': base64Image,
              'model': profile.preferredModel,
              'profile': profile.toJson(),
            }),
          )
          .timeout(const Duration(seconds: 45));

      final rawBody = utf8.decode(response.bodyBytes);
      if (response.statusCode == 200) {
        bmMaybeShowRatingPopup();
        final data = jsonDecode(rawBody);
        if (data is Map<String, dynamic>) {
          _applyQuotasFromResponse(data['quotas']);
          final calAnalysis = data['calorie_analysis'];
          Map<String, dynamic>? parsedResult;
          if (calAnalysis is Map<String, dynamic> &&
              calAnalysis['calories'] != null) {
            parsedResult = {
              'title': (calAnalysis['title'] ?? (foodDescription.isEmpty ? 'وعده بررسی‌شده با تصویر 📸' : foodDescription)).toString(),
              'calories': (calAnalysis['calories'] as num?)?.toInt() ?? 280,
              'proteinG': (calAnalysis['proteinG'] as num?)?.toInt() ?? 18,
              'carbsG': (calAnalysis['carbsG'] as num?)?.toInt() ?? 30,
              'fatG': (calAnalysis['fatG'] as num?)?.toInt() ?? 10,
              'coachTip': (calAnalysis['coachTip'] ?? data['reply'] ?? '')
                  .toString(),
            };
          } else if (data['reply'] != null) {
            final replyStr = data['reply'].toString();
            final calMatch = RegExp(r'(\d{2,4})\s*(?:کالری|kcal|کیلوکالری)', caseSensitive: false).firstMatch(replyStr);
            parsedResult = {
              'title': foodDescription.isEmpty
                  ? 'وعده بررسی‌شده با تصویر 📸'
                  : foodDescription,
              'calories': int.tryParse(calMatch?.group(1) ?? '') ?? 300,
              'proteinG': 15,
              'carbsG': 35,
              'fatG': 10,
              'coachTip': replyStr,
            };
          }
          if (parsedResult != null) {
            await saveCustomAiFood(parsedResult);
            isLoadingAi = false;
            notifyListeners();
            return parsedResult;
          }
        }
      } else {
        String errMsg = 'خطا در آنالیز غذا (کد ${response.statusCode}) — دوباره تلاش کن رفیق!';
        try {
          final errData = jsonDecode(rawBody);
          if (errData is Map && (errData['message'] != null || errData['error'] != null)) {
            errMsg = (errData['message'] ?? errData['error']).toString();
          }
        } catch (_) {}
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration: const Duration(seconds: 10), content: Text(errMsg)));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(duration: const Duration(seconds: 10), 
            content: Text('پاسخی از هوش مصنوعی نرسید (احتمالاً اینترنت کند بود) — یه بار دیگه امتحان کن! 🌐'),
          ),
        );
      }
    }

    isLoadingAi = false;
    notifyListeners();
    return null;
  }

  // درخواست برنامه غذایی ۷ روزه کاملاً متنوع از هوش مصنوعی (فقط بعد از باز شدن قفل ۳ مرحله‌ای!)
  Future<bool> requestAiWeeklyMealPlan(BuildContext context) async {
    if (aiLockStage != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: const Duration(seconds: 10), 
          content: Text(
            'رفیق برای دریافت برنامه غذایی از هوش مصنوعی، اول قفل ۳ مرحله‌ای (ورود ⬅️ فرم ⬅️ اشتراک) رو تکمیل کن! 🔐🔥',
          ),
        ),
      );
      return false;
    }

    final online = await ensureOnlineOrShowEarthBurn(context);
    if (!online) return false;

    isLoadingAi = true;
    notifyListeners();

    bool parsedFromServerJson = false;
    try {
      final uri = Uri.parse('${AppConfig.serverBaseUrl}/api/ai/weekly-plan');
      final res = await http
          .post(
            uri,
            headers: _authHeaders,
            body: jsonEncode({
              'mode': 'weekly_plan',
              'model': profile.preferredModel,
              'profile': profile.toJson(),
              'prompt':
                  'بر اساس پرونده بدنی من (هدف: ${AppConfig.goalLabel(profile.goal)}، بودجه: ${AppConfig.budgetLabel(profile.budgetTier)}، تمرین: ${AppConfig.workoutDaysLabel(profile.workoutDaysPerWeek)}، حافظه مربی: ${profile.aiCoachMemory}) یک برنامه غذایی ۷ روزه کاملاً متنوع برای شنبه تا جمعه بچین که هیچ دو روزی غذای تکراری نداشته باشن.',
            }),
          )
          .timeout(const Duration(seconds: 45));

      if (res.statusCode == 200) {
        bmMaybeShowRatingPopup();
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        if (data is Map<String, dynamic>) {
          _applyQuotasFromResponse(data['quotas']);
          final rawPlan = data['weekly_meal_plan'];
          if (rawPlan is Map<String, dynamic> && rawPlan.isNotEmpty) {
            final Map<String, List<MealPlanSlot>> built = {};
            for (final day in weekDays) {
              final dayList = rawPlan[day];
              if (dayList is List && dayList.isNotEmpty) {
                built[day] = dayList
                    .map(
                      (e) => MealPlanSlot.fromJson(e as Map<String, dynamic>),
                    )
                    .toList();
              }
            }
            if (built.length >= 5) {
              weeklyMealPlan = built;
              parsedFromServerJson = true;
            }
          }
        }
      } else if (res.statusCode == 429 || res.statusCode == 403) {
        String errMsg = 'سهمیه‌ت تموم شده رفیق 😉';
        try {
          final errData = jsonDecode(utf8.decode(res.bodyBytes));
          if (errData is Map<String, dynamic>) {
            _applyQuotasFromResponse(errData['quotas']);
            if (errData['message'] != null) errMsg = errData['message'].toString();
            else if (errData['error'] != null) errMsg = errData['error'].toString();
          }
        } catch (_) {}
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration: const Duration(seconds: 10), content: Text(errMsg)));
        }
        isLoadingAi = false;
        notifyListeners();
        return false;
      }
    } catch (_) {}

    if (!parsedFromServerJson) {
      isLoadingAi = false;
      notifyListeners();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(duration: const Duration(seconds: 10), 
            content: Text('رفیق الان ترافیک سرورهای هوش مصنوعی خیلی بالاست! 😅 مشکل از برنامه ما نیست و سهمیه‌ات هم اصلاً کم نشده؛ چند دقیقه دیگه دوباره امتحان کن تا جوابت رو بدم! ❤️🙏'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      return false;
    }

    await saveAllToDisk();
    isLoadingAi = false;
    notifyListeners();
    return true;
  }

  // ارسال پیام به چت مربی هوشمند در کلودفلر
  Future<void> sendChatMessageToCoach(
    BuildContext context,
    String text,
  ) async {
    final clean = text.trim();
    if (clean.isEmpty) return;

    if (aiLockStage != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: const Duration(seconds: 10), 
          content: Text(
            'رفیق برای گفتگو با مربی هوشمند، اول قفل ۳ مرحله‌ای رو باز کن! 🔐✨',
          ),
        ),
      );
      return;
    }

    final online = await ensureOnlineOrShowEarthBurn(context);
    if (!online) return;

    final cost = AppConfig.estimateTokenAndCoinCost(
      clean,
      memoryText: profile.aiCoachMemory,
    );

    final now = TimeOfDay.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    chatMessages.add(
      ChatMessageModel(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        isUser: true,
        text: clean,
        timeLabel: timeStr,
        estimatedTokens: cost['tokens'] ?? 800,
        estimatedCoins: cost['coins'] ?? 3,
      ),
    );
    isLoadingAi = true;
    notifyListeners();

    String aiReply = '';
    try {
      final uri = Uri.parse('${AppConfig.serverBaseUrl}/api/ai/chat');
      final prevMsgs = chatMessages.where((m) => m.id != 'welcome_ai').toList();
      if (prevMsgs.isNotEmpty) prevMsgs.removeLast();
      final historySlice = prevMsgs.length > 20
          ? prevMsgs.sublist(prevMsgs.length - 20)
          : prevMsgs;
      final historyPayload = historySlice
          .map((m) => {'role': m.isUser ? 'user' : 'model', 'text': m.text})
          .toList();
      final response = await http
          .post(
            uri,
            headers: _authHeaders,
            body: jsonEncode({
              'prompt': clean,
              'model': profile.preferredModel,
              'profile': profile.toJson(),
              'history': historyPayload,
            }),
          )
          .timeout(const Duration(seconds: 16));

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 200 && decoded is Map<String, dynamic>) {
        bmMaybeShowRatingPopup();
        aiReply = (decoded['reply'] ?? decoded['text'] ?? '').toString();
        _applyQuotasFromResponse(decoded['quotas']);

        // اگر ایجنت کلودفلر تعداد لیوان‌های آب یا پروفایل را تغییر داد، اعمالش کن!
        final actions = decoded['actions_applied'];
        if (actions is Map<String, dynamic>) {
          if (actions['waterGoalGlasses'] != null) {
            targetWaterGlasses = (actions['waterGoalGlasses'] as num).toInt();
          }
          if (actions.containsKey('aiCoachMemory') && actions['aiCoachMemory'] != null) {
            final newMem = actions['aiCoachMemory'].toString();
            profile.aiCoachMemory = newMem;
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  duration: Duration(seconds: 10),
                  content: Text('🧠 حافظه هوش مصنوعی با موفقیت در پروفایلت به‌روزرسانی شد! ✅'),
                  backgroundColor: Color(0xFF00C896),
                ),
              );
            }
          }
        }
      } else if (decoded is Map<String, dynamic> &&
          decoded['message'] != null) {
        aiReply = decoded['message'].toString();
      }
    } catch (_) {}

    if (aiReply.trim().isEmpty) {
      aiReply =
          'یه اختلال لحظه‌ای توی ارتباط با سرور پیش اومد رفیق! چند ثانیه دیگه دوباره پیامت رو بفرست تا کامل راهنماییت کنم 🙏🔥';
    }

    chatMessages.add(
      ChatMessageModel(
        id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        text: aiReply,
        timeLabel: timeStr,
        estimatedTokens: cost['tokens'] ?? 800,
        estimatedCoins: cost['coins'] ?? 3,
      ),
    );

    isLoadingAi = false;
    await saveAllToDisk();
    notifyListeners();
  }

  String _ceoPanelPassword = '';
  Map<String, dynamic> adminFullStats = {};

  // دریافت آمار زنده پنل محرمانه مدیرعامل از کلودفلر (قفل دو‌لایه: ایمیل مدیرعامل + رمز سمت سرور)
  Future<Map<String, dynamic>> fetchCeoAdminLiveStats({String? password}) async {
    if (!profile.isAdmin) {
      return {'ok': false, 'error': 'دسترسی غیرمجاز 🔒'};
    }
    final String passToUse = (password ?? _ceoPanelPassword).trim();
    if (passToUse.isEmpty) {
      return {'ok': false, 'needPassword': true, 'error': 'رمز پنل وارد نشده است'};
    }
    try {
      final uri = Uri.parse('${AppConfig.serverBaseUrl}/api/admin/stats');
      final res = await http
          .get(
            uri,
            headers: {
              ..._authHeaders,
              'X-Admin-Password': passToUse,
            },
          )
          .timeout(const Duration(seconds: 12));
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (res.statusCode == 200 && data is Map<String, dynamic>) {
        _ceoPanelPassword = passToUse;
        adminFullStats = data;
        adminTotalUsers = (data['total_registered_users'] as num?)?.toInt() ?? 0;
        adminActiveSubscribers = (data['active_beta_subscribers'] as num?)?.toInt() ?? 0;
        adminTodayAiRequests = (data['today_ai_requests'] as num?)?.toInt() ?? 0;
        adminTotalDonationsToman = (data['total_donations_toman'] as num?)?.toInt() ?? 0;
        adminDonationsCount = (data['donations_count'] as num?)?.toInt() ?? 0;

        final seg = data['economic_segments'];
        if (seg is Map<String, dynamic>) {
          adminTierBaseCount = (seg['base_under_20m'] as num?)?.toInt() ?? 0;
          adminTierMidCount = (seg['mid_20m_to_50m'] as num?)?.toInt() ?? 0;
          adminTierFlagshipCount = (seg['flagship_50m_to_100m'] as num?)?.toInt() ?? 0;
          adminTierVipWhalesCount = (seg['vip_whales_over_100m'] as num?)?.toInt() ?? 0;
        }

        final dir = data['users_directory'];
        if (dir is List) {
          adminUsersDirectory = dir
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
        }
        notifyListeners();
        return {'ok': true};
      }
      final errMsg = (data is Map && data['error'] != null)
          ? data['error'].toString()
          : 'رمز اشتباه است یا دسترسی تایید نشد 🔒';
      return {'ok': false, 'needPassword': res.statusCode == 401, 'error': errMsg};
    } catch (e) {
      return {'ok': false, 'error': 'خطای ارتباط با کلودفلر: $e'};
    }
  }

  Future<bool> clearCeoErrorRadar() async {
    if (!profile.isAdmin || _ceoPanelPassword.isEmpty) return false;
    try {
      final uri = Uri.parse('${AppConfig.serverBaseUrl}/api/admin/errors/clear');
      final res = await http
          .post(
            uri,
            headers: {
              ..._authHeaders,
              'X-Admin-Password': _ceoPanelPassword,
            },
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        await fetchCeoAdminLiveStats();
        return true;
      }
    } catch (_) {}
    return false;
  }

  // ساخت کد تخفیف جدید برای کانال @bodymod_channel توسط مدیرعامل (متین)
  Future<String> createCeoDiscountCode({
    required String code,
    required int percent,
  }) async {
    if (!profile.isAdmin) return 'دسترسی غیرمجاز!';
    try {
      final uri = Uri.parse('${AppConfig.serverBaseUrl}/api/admin/discount');
      final res = await http
          .post(
            uri,
            headers: _authHeaders,
            body: jsonEncode({'code': code.trim(), 'percent': percent}),
          )
          .timeout(const Duration(seconds: 8));
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      return (data['message'] ?? data['error'] ?? 'انجام شد').toString();
    } catch (_) {
      return 'خطا در ارتباط با سرور کلودفلر!';
    }
  }
}

// ============================================================================
// 7. STEP 1 AUTH MODAL (GOOGLE SIGN-IN OR BALE SAFIR MOBILE OTP)
// ============================================================================

class TwoStepAuthBottomSheet extends StatefulWidget {
  final BodyModController controller;

  const TwoStepAuthBottomSheet({super.key, required this.controller});

  @override
  State<TwoStepAuthBottomSheet> createState() => _TwoStepAuthBottomSheetState();
}

class _TwoStepAuthBottomSheetState extends State<TwoStepAuthBottomSheet> {
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _otpCtrl = TextEditingController();
  final TextEditingController _refCodeCtrl = TextEditingController();
  bool _otpSent = false;
  bool _busy = false;
  String? _statusMsg;
  int _resendSecondsLeft = 0;
  Timer? _resendTimer;

  void _startResendCountdown() {
    _resendTimer?.cancel();
    setState(() {
      _resendSecondsLeft = 30;
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSecondsLeft > 0) {
        setState(() {
          _resendSecondsLeft -= 1;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _refCodeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) { 
    final c = widget.controller;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '🔐 ورود یا ثبت‌نام در بادی‌مود',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                    color: bmTextColor,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: bmTextSubColor),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'با اکانت گوگل یا شماره موبایلت وارد شو؛ اگر قبلاً فرم مشخصاتت رو پر کرده باشی مستقیم میری داخل برنامه! 🚀',
              style: TextStyle(fontSize: 12.8, color: bmTextSubColor, height: 1.5),
            ),
            const SizedBox(height: 16),

            // فیلد اختیاری کد دعوت + هشدار مهم قبل از ورود
            TextField(
              controller: _refCodeCtrl,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'کد دعوت دوستت (اختیاری - مثلاً BM-12345678910)',
                prefixIcon: Icon(Icons.card_giftcard_rounded),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: BMColors.warningAmber.withOpacity(0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BMColors.warningAmber.withOpacity(0.6)),
              ),
              child: Text(
                '⚠️ اگه کد دعوت داری و میخای از گوگل استفاده کنی، قبل از زدن دکمه گوگل باید کد دعوتت رو بزنی وگرنه دیگه نمیتونی کد بزنی',
                style: TextStyle(
                  fontSize: 11.8,
                  fontWeight: FontWeight.w800,
                  color: BMColors.warningAmber,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 14),

            // روش اول: ورود نیتیو با گوگل (Google Sign-In)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BMColors.neonCyan,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() => _busy = true);
                        final res = await c.loginWithNativeGoogle(
                          context,
                          referralCode: _refCodeCtrl.text.trim(),
                        );
                        if (!mounted) return;
                        setState(() => _busy = false);
                        if (res != null && res['loggedIn'] == true) {
                          Navigator.of(context).pop(res);
                        }
                      },
                icon: const Icon(Icons.account_circle_rounded, size: 22),
                label: const Text(
                  'ورود سریع با اکانت گوگل (Google)',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                '— یا ورود با شماره موبایل (کد تایید بله) —',
                style: TextStyle(fontSize: 12, color: bmTextMutedColor),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'شماره موبایل (مثلاً 09123456789)',
                prefixIcon: Icon(Icons.phone_android_rounded),
              ),
            ),
            if (_otpSent) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'کد تایید ۴ رقمی ارسال‌شده در بله',
                  prefixIcon: Icon(Icons.pin_outlined),
                ),
              ),
            ],
            if (_statusMsg != null) ...[
              const SizedBox(height: 10),
              Text(
                _statusMsg!,
                style: TextStyle(
                  fontSize: 12.5,
                  color: BMColors.neonCyan,
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BMColors.neonGreen,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _busy
                    ? null
                    : () async {
                        final phone = _phoneCtrl.text.trim();
                        if (phone.isEmpty) return;
                        setState(() => _busy = true);
                        if (!_otpSent) {
                          final res = await c.sendPhoneOtp(context, phone);
                          if (!mounted) return;
                          final sentOk = res['ok'] == true;
                          setState(() {
                            _busy = false;
                            _otpSent = sentOk;
                            _statusMsg = res['message']?.toString();
                          });
                          if (sentOk) {
                            _startResendCountdown();
                          }
                        } else {
                          final code = _otpCtrl.text.trim();
                          if (code.isEmpty) {
                            setState(() => _busy = false);
                            return;
                          }
                          final res = await c.verifyPhoneOtp(
                            context,
                            rawPhone: phone,
                            otpCode: code,
                            referralCode: _refCodeCtrl.text.trim(),
                          );
                          if (!mounted) return;
                          setState(() => _busy = false);
                          if (res['ok'] == true) {
                            Navigator.of(context).pop({
                              'loggedIn': true,
                              'hasExistingProfile':
                                  res['hasExistingProfile'] == true,
                            });
                          } else {
                            setState(
                              () => _statusMsg = res['message']?.toString(),
                            );
                          }
                        }
                      },
                icon: Icon(
                  _otpSent
                      ? Icons.verified_user_rounded
                      : Icons.sms_outlined,
                  size: 19,
                ),
                label: Text(
                  _otpSent
                      ? 'تایید کد و ورود به بادی‌مود 🚀'
                      : 'دریافت کد تایید ۴ رقمی 📩',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
            if (_otpSent) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: (_busy || _resendSecondsLeft > 0)
                        ? null
                        : () async {
                            final phone = _phoneCtrl.text.trim();
                            if (phone.isEmpty) return;
                            setState(() => _busy = true);
                            final res = await c.sendPhoneOtp(context, phone);
                            if (!mounted) return;
                            setState(() {
                              _busy = false;
                              _statusMsg = res['message']?.toString();
                            });
                            if (res['ok'] == true) {
                              _otpCtrl.clear();
                              _startResendCountdown();
                            }
                          },
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: Text(
                      _resendSecondsLeft > 0
                          ? 'ارسال مجدد کد ($_resendSecondsLeft ثانیه) ⏳'
                          : 'ارسال مجدد کد تایید 🔄',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: _resendSecondsLeft > 0
                            ? bmTextMutedColor
                            : BMColors.neonCyan,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () {
                            _resendTimer?.cancel();
                            setState(() {
                              _otpSent = false;
                              _resendSecondsLeft = 0;
                              _otpCtrl.clear();
                              _statusMsg = null;
                            });
                          },
                    child: Text(
                      'ویرایش شماره ✏️',
                      style: TextStyle(fontSize: 12, color: bmTextSubColor),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 8. STEP 2 REGISTRATION FORM POPUP (WITH ❌ CLOSE BUTTON) & EDITABLE FORM
// ============================================================================

class RegistrationProfileFormDialog extends StatelessWidget {
  final BodyModController controller;

  const RegistrationProfileFormDialog({super.key, required this.controller});

  @override
  Widget build(BuildContext context) { 
    return Dialog(
      backgroundColor: BMColors.surfaceDark,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: BMColors.neonCyan, width: 1.5),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // هدر پاپ‌آپ همراه با دکمه ضربدر (❌) برای بستن در صورت تمایل کاربر
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                children: [
                  const Text('📋✨ ', style: TextStyle(fontSize: 20)),
                  Expanded(
                    child: Text(
                      'تکمیل پرونده بدنی و حافظه مربی (مرحله ۲)',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: bmTextColor,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'بستن و تکمیل در زمان دیگر',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: bmTextSubColor,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: EditableBodyProfileFormWidget(
                  controller: controller,
                  isInsidePopup: true,
                  onSaved: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EditableBodyProfileFormWidget extends StatefulWidget {
  final BodyModController controller;
  final bool isInsidePopup;
  final VoidCallback? onSaved;

  const EditableBodyProfileFormWidget({
    super.key,
    required this.controller,
    this.isInsidePopup = false,
    this.onSaved,
  });

  @override
  State<EditableBodyProfileFormWidget> createState() =>
      _EditableBodyProfileFormWidgetState();
}

class _EditableBodyProfileFormWidgetState
    extends State<EditableBodyProfileFormWidget> {
  late TextEditingController _nameCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _targetWeightCtrl;
  late TextEditingController _memoryCtrl;
  late TextEditingController _cityCtrl;

  late String _selectedGender;
  late String _selectedGoal;
  late String _selectedWorkoutDays;
  late String _selectedWorkoutPlace;
  late List<String> _selectedTargetMuscles;
  late String _selectedBudgetTier;
  late String _selectedSupplementMode;
  bool? _rulesQuizQ1;
  bool? _rulesQuizQ2;
  String _rulesQuizError = '';

  @override
  void initState() {
    super.initState();
    final p = widget.controller.profile;
    _nameCtrl = TextEditingController(text: ((p.displayName).toString().trim() == 'رفیق ورزشکار' || (p.displayName).toString().trim() == 'ورزشکار') ? '' : (p.displayName).toString());
    _ageCtrl = TextEditingController(text: p.birthDate.isNotEmpty ? p.birthDate : _bmSavedBirthStr);
    final bool isFreshSignUp = !p.isProfileCompleted;
    _heightCtrl = TextEditingController(text: isFreshSignUp ? '' : p.heightCm.toString());
    _weightCtrl = TextEditingController(text: isFreshSignUp ? '' : p.weightKg.toString());
    _targetWeightCtrl = TextEditingController(
      text: isFreshSignUp ? '' : p.targetWeightKg.toString(),
    );
    _memoryCtrl = TextEditingController(text: p.aiCoachMemory);
    _cityCtrl = TextEditingController(text: p.city);

    _selectedGender = p.gender;
    _selectedGoal = AppConfig.goalOptions.containsKey(p.goal)
        ? p.goal
        : 'gain_muscle';
    _selectedWorkoutDays =
        AppConfig.workoutDaysOptions.containsKey(p.workoutDaysPerWeek)
        ? p.workoutDaysPerWeek
        : 'd3';
    const validPlaces = ['home_dumbbell', 'gym', 'bodyweight'];
    _selectedWorkoutPlace = validPlaces.contains(p.workoutPlace) ? p.workoutPlace : 'bodyweight';
    _selectedTargetMuscles = p.targetMuscles.isNotEmpty ? List<String>.from(p.targetMuscles) : ['کل بدن'];
    if (_selectedGoal == 'gain_bulk') {
      _selectedWorkoutDays = 'none';
    }
    bmGlobalEquipment = _selectedWorkoutPlace.toString();
    _selectedBudgetTier = AppConfig.budgetTierOptions.containsKey(p.budgetTier)
        ? p.budgetTier
        : AppConfig.budgetBase;
    _selectedSupplementMode = p.supplementPreference;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _targetWeightCtrl.dispose();
    _memoryCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) { 
    final c = widget.controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'نام یا لقب قهرمانی شما', hintText: 'رفیق ورزشکار', floatingLabelBehavior: FloatingLabelBehavior.always,
            prefixIcon: Icon(Icons.badge_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _cityCtrl,
          decoration: const InputDecoration(
            labelText: 'شهر محل سکونت 🏙️',
            hintText: 'مثلاً تهران، ارومیه، اصفهان، مشهد...',
            helperText: 'برای اینکه هوش مصنوعی غذاها، فرهنگ و رسوم شهرت رو بدونه 🍲',
            helperMaxLines: 2,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            prefixIcon: Icon(Icons.location_city_rounded),
          ),
        ),
        const SizedBox(height: 12),

        // حداکثر ۲ فیلد در هر ردیف تا هیچ عنوانی بریده نشود!
        Row(
          children: [
            Expanded(flex: 2, 
              child: BmBirthDateThreeBoxes(controller: _ageCtrl),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedGender,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'جنسیت'),
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('آقا 👨')),
                  DropdownMenuItem(value: 'female', child: Text('خانم 👩')),
                ],
                onChanged: (v) =>
                    setState(() => _selectedGender = v ?? 'male'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _heightCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'قد (سانتی‌متر)',
                  hintText: 'مثلاً: ۱۷۵',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _weightCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'وزن فعلی (کیلوگرم)',
                  hintText: 'مثلاً: ۷۰',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        TextField(
          controller: _targetWeightCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'وزن هدف شما (کیلوگرم)',
            hintText: 'مثلاً: ۷۵',
            prefixIcon: Icon(Icons.flag_outlined),
          ),
        ),
        const SizedBox(height: 12),

        // ۶ هدف دقیق بدنسازی و تناسب اندام
        DropdownButtonFormField<String>(
          value: _selectedGoal,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'هدف اصلی شما 🎯',
          ),
          items: AppConfig.goalOptions.entries
              .map(
                (e) => DropdownMenuItem<String>(
                  value: e.key,
                  child: Text(e.value, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() {
            _selectedGoal = v ?? 'gain_muscle';
            if (_selectedGoal == 'gain_bulk') {
              _selectedWorkoutDays = 'none';
            }
          }),
        ),
        const SizedBox(height: 14),

        // سوال تعداد روزهای تمرین در هفته (در هدف افزایش وزن عمومی غیرفعال و خاکستری می‌شود)
        Opacity(
          opacity: _selectedGoal == 'gain_bulk' ? 0.42 : 1.0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _selectedGoal == 'gain_bulk'
                    ? '🏋️‍♂️ برای افزایش وزن عمومی نیازی به تمرین نیست (غیرفعال شد) 🍽️'
                    : '🏋️‍♂️ چند روز در هفته تمرین میکنی؟ مناسب عضله سازی (هرچه بیشتر تمرین کنی، سریعتر به هدفت میرسی)',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: _selectedGoal == 'gain_bulk' ? bmTextMutedColor : BMColors.neonCyan,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _selectedGoal == 'gain_bulk' ? 'none' : _selectedWorkoutDays,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'تعداد روزهای تمرین در هفته',
                  enabled: _selectedGoal != 'gain_bulk',
                ),
                items: AppConfig.workoutDaysOptions.entries
                    .map(
                      (e) => DropdownMenuItem<String>(
                        value: e.key,
                        child: Text(e.value, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: _selectedGoal == 'gain_bulk'
                    ? null
                    : (v) => setState(() => _selectedWorkoutDays = v ?? 'd3'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // محل تمرین و تجهیزات (اگر کاربر تمرین نداشته باشد غیرفعال و خاکستری می‌شود)
        Opacity(
          opacity: (_selectedGoal == 'gain_bulk' || _selectedWorkoutDays == 'none') ? 0.42 : 1.0,
          child: DropdownButtonFormField<String>(
            value: _selectedWorkoutPlace,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: (_selectedGoal == 'gain_bulk' || _selectedWorkoutDays == 'none')
                  ? 'محل تمرین و تجهیزات (نیازی به تمرین نیست) 🏟️'
                  : 'محل تمرین و تجهیزات 🏟️',
              enabled: !(_selectedGoal == 'gain_bulk' || _selectedWorkoutDays == 'none'),
            ),
            items: const [
              DropdownMenuItem(
                value: 'home_dumbbell',
                child: Text('تمرین در خانه با دمبل 🏠💪'),
              ),
              DropdownMenuItem(
                value: 'gym',
                child: Text('باشگاه بدنسازی کامل 🏟️'),
              ),
              DropdownMenuItem(
                value: 'bodyweight',
                child: Text('در خانه بدون تجهیزات (وزن بدن) 🤸‍♂️'),
              ),
            ],
            onChanged: (_selectedGoal == 'gain_bulk' || _selectedWorkoutDays == 'none')
                ? null
                : (v) => setState(() => _selectedWorkoutPlace = v ?? 'home_dumbbell'),
          ),
        ),
        const SizedBox(height: 12),

        // انتخاب چندتایی عضلات و نواحی هدف برای تقویت
        Opacity(
          opacity: (_selectedGoal == 'gain_bulk' || _selectedWorkoutDays == 'none') ? 0.42 : 1.0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '💪 کدوم قسمت‌های بدنت رو می‌خوای تقویت کنی؟ (چندانتخابی؛ هرچند تا دوست داری انتخاب کن!)',
                style: TextStyle(
                  fontSize: 12.2,
                  fontWeight: FontWeight.w800,
                  color: (_selectedGoal == 'gain_bulk' || _selectedWorkoutDays == 'none') ? bmTextMutedColor : BMColors.neonCyan,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: bmTargetMuscleOptions.map((m) {
                  final isSel = _selectedTargetMuscles.contains(m);
                  final disabled = _selectedGoal == 'gain_bulk' || _selectedWorkoutDays == 'none';
                  return FilterChip(
                    selected: isSel,
                    selectedColor: BMColors.neonGreen,
                    checkmarkColor: Colors.black,
                    label: Text(
                      m,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: isSel ? Colors.black : bmTextColor,
                      ),
                    ),
                    onSelected: disabled
                        ? null
                        : (val) {
                            setState(() {
                              if (val) {
                                if (!_selectedTargetMuscles.contains(m)) {
                                  _selectedTargetMuscles.add(m);
                                }
                              } else {
                                _selectedTargetMuscles.remove(m);
                                if (_selectedTargetMuscles.isEmpty) {
                                  _selectedTargetMuscles.add('کل بدن');
                                }
                              }
                            });
                          },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ۴ سطح وضعیت اقتصادی و میزان درآمد ماهانه
        Text(
          '💰 وضعیت اقتصادی (برای اینکه مربی هوش مصنوعیت توصیه واقعی‌تری داشته باشه)',
          style: TextStyle(
            fontSize: 12.2,
            fontWeight: FontWeight.w800,
            color: BMColors.neonCyan,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _selectedBudgetTier,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'میزان درآمد شما در ماه 💰',
          ),
          items: AppConfig.budgetTierOptions.entries
              .map(
                (e) => DropdownMenuItem<String>(
                  value: e.key,
                  child: Text(e.value, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (v) =>
              setState(() => _selectedBudgetTier = v ?? AppConfig.budgetBase),
        ),
        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          value: _selectedSupplementMode,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'ترجیح مکمل‌ها و شیک‌های ورزشی 🥤',
          ),
          items: const [
            DropdownMenuItem(
              value: 'commercial',
              child: Text('مکمل‌های ورزشی استاندارد (وی، کراتین و...) 💊'),
            ),
            DropdownMenuItem(
              value: 'homemade',
              child: Text('مکمل‌ها و شیک‌های دست‌ساز خانگی طبیعی 🍌🥜'),
            ),
          ],
          onChanged: (v) => setState(
            () => _selectedSupplementMode = v ?? 'commercial',
          ),
        ),
        const SizedBox(height: 16),

        // کادر حافظه بلندمدت هوش مصنوعی داخل فرم ثبت‌نام (و قابل ویرایش در پروفایل!)
        Text(
          '🧠 حافظه بلندمدت هوش مصنوعی (برای شخصی‌سازی دقیق برنامه غذایی و تمرین):',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 13.5,
            color: bmTextColor,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _memoryCtrl,
          maxLines: 6,
          minLines: 5,
          decoration: const InputDecoration(
            hintText: AppConfig.aiMemoryHintText,
            hintMaxLines: 8,
          ),
        ),
        const SizedBox(height: 16),

        if (widget.isInsidePopup || !c.profile.isProfileCompleted) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.28),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: BMColors.neonCyan.withOpacity(0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '📜 قوانین خودمونی بادی‌مود (فقط ۷ تاست!)',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5, color: BMColors.neonCyan),
                ),
                const SizedBox(height: 8),
                const Text(
                  'رفیق من خودم هیچوقت قوانین رو نمی‌خوندم 🤣 و به تو هم حق میدم 😂\nاما اینا هم خیلی مهمه و هم کمه و وقتتو نمی‌گیره؛ فقط همین ۷ تاست که اسکرول کنی می‌بینی 👇',
                  style: TextStyle(fontSize: 12.5, height: 1.55, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                const Text(
                  '۱. هوش مصنوعی بادی‌مود دکتر یا متخصص نیست رفیق! 🩺 اگه مریض شدی یا مشکل اورژانسی داری حتماً برو دکتر؛ ولی برای مشورت‌های روزمره‌ی سلامتی، تغذیه و ورزشِ غیراورژانسی، بله می‌تونه جای دکتر یا مربی بدنسازی رو برات بگیره 😂\n\n'
                  '۲. عددهای هوش مصنوعی تقریبیه 🤖 کالری، پروتئین، کربوهیدرات و چربی‌هایی که هوش مصنوعی از رو عکس یا متنِ غذات درمیاره ترازوی آزمایشگاهی نیست؛ ولی ۹۹.۹ درصد به واقعیت نزدیکه 😂\n\n'
                  '۳. اطلاعاتت رو درست و کامل بگو ✍️ برنامه‌هات دقیقاً رو حساب اطلاعاتی چیده می‌شه که اینجا می‌نویسی (به‌خصوص اطلاعات شخصی‌تر و حساسیت‌هایی که به هوش مصنوعی می‌گی). با اینکه دکتر نیستم ولی پیشنهاداتی که می‌گم براساس خود تو شخصی‌سازی می‌شه؛ اگه اطلاعات واقعی خودتو ندی یا کم‌کاری کنی و ناقص بگی ممکنه پیشنهاد هوش مصنوعی نتیجه برعکس داشته باشه یا حتی خدای نکرده ممکنه بهت آسیب بزنه!\n\n'
                  '۴. کلک و تقلب ممنوع! 🕵️‍♂️ رو هر گوشی فقط ۲ تا اکانت (یکی گوگل، یکی شماره موبایل) می‌تونی بسازی. اگه بخوای به خودت کد دعوت بزنی یا از نسخه‌های غیررسمی بیرون بازار و مایکت استفاده کنی، سیستم مچتو می‌گیره و حسابت قفل می‌شه 😉\n\n'
                  '۵. خریدا دست بازار و مایکته 💳 همه‌ی پرداخت‌های اشتراک و حمایت مالی فقط از درگاه رسمی کافه‌بازار و مایکت انجام می‌شه و پیگیری یا برگشت پولش هم با قوانین همون مارکت‌هاست.\n\n'
                  '۶. اطلاعاتت کاملاً محرمانه‌ست و فقط برای ساخت برنامه‌ی اختصاصی خودت و ذخیره شدن حسابت استفاده می‌شه 🔒\n\n'
                  '۷. رفیق بادی‌مود دستیار هوشمند توئه و مثل همه هوش مصنوعی‌های دنیا ممکنه اشتباه کنه 🤖⚠️',
                  style: TextStyle(fontSize: 12, height: 1.65),
                ),
                const Divider(height: 22),
                Text(
                  '🎓 امتحانِ ریز ببینم واقعاً خوندی یا فقط رد کردی 😂:',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: BMColors.warningAmber),
                ),
                const SizedBox(height: 10),
                const Text('۱. هوش مصنوعی بادی‌مود دکتر یا متخصص هست؟', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: _rulesQuizQ1 == true ? BMColors.neonCyan.withOpacity(0.25) : null,
                          side: BorderSide(color: _rulesQuizQ1 == true ? BMColors.neonCyan : Colors.white24),
                        ),
                        onPressed: () => setState(() { _rulesQuizQ1 = true; _rulesQuizError = ''; }),
                        child: const Text('بله'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: _rulesQuizQ1 == false ? BMColors.neonCyan.withOpacity(0.25) : null,
                          side: BorderSide(color: _rulesQuizQ1 == false ? BMColors.neonCyan : Colors.white24),
                        ),
                        onPressed: () => setState(() { _rulesQuizQ1 = false; _rulesQuizError = ''; }),
                        child: const Text('خیر'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text('۲. می‌تونه جای دکتر رو بگیره؟', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: _rulesQuizQ2 == true ? BMColors.neonCyan.withOpacity(0.25) : null,
                          side: BorderSide(color: _rulesQuizQ2 == true ? BMColors.neonCyan : Colors.white24),
                        ),
                        onPressed: () => setState(() { _rulesQuizQ2 = true; _rulesQuizError = ''; }),
                        child: const Text('بله'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: _rulesQuizQ2 == false ? BMColors.neonCyan.withOpacity(0.25) : null,
                          side: BorderSide(color: _rulesQuizQ2 == false ? BMColors.neonCyan : Colors.white24),
                        ),
                        onPressed: () => setState(() { _rulesQuizQ2 = false; _rulesQuizError = ''; }),
                        child: const Text('خیر'),
                      ),
                    ),
                  ],
                ),
                if (_rulesQuizError.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    _rulesQuizError,
                    style: const TextStyle(color: Colors.redAccent, fontSize: 12.5, fontWeight: FontWeight.w800, height: 1.5),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: BMColors.neonGreen,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () async {
              final hVal = double.tryParse(_heightCtrl.text.trim());
              final wVal = double.tryParse(_weightCtrl.text.trim());
              final twVal = double.tryParse(_targetWeightCtrl.text.trim());
              if (hVal == null || hVal < 80 || wVal == null || wVal < 25 || twVal == null || twVal < 25) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(duration: const Duration(seconds: 10), content: Text('رفیق اول قد، وزن فعلی و وزن هدفت رو دقیق وارد کن! ✍️')),
                );
                return;
              }
              if (widget.isInsidePopup || !c.profile.isProfileCompleted) {
                if (_rulesQuizQ1 == null || _rulesQuizQ2 == null) {
                  setState(() {
                    _rulesQuizError = 'رفیق اول به هر دو تا سوال امتحانِ بالا جواب بده تا دکمه باز شه! 😉';
                  });
                  return;
                }
                if (_rulesQuizQ1 != false || _rulesQuizQ2 != true) {
                  setState(() {
                    _rulesQuizError = 'ای کلک! قوانین رو نخوندی فقط یه چیزی زدی 🤣 یه بار دیگه بند ۱ تا ۷ رو بخون بعد جواب درست رو انتخاب کن!';
                  });
                  return;
                }
              }
              BmNativeBridge.scheduleBlueHeartMorningReminder();
              final bool noWorkoutSelected = _selectedGoal == 'gain_bulk' || _selectedWorkoutDays == 'none';
              await c.saveAndSyncBodyProfileForm(
                context,
                displayName: _nameCtrl.text,
                birthDate: _ageCtrl.text.trim(),
                age: (bmCalculateAgeFromBirthDate(_ageCtrl.text) ?? int.tryParse(_ageCtrl.text)) ?? 21,
                gender: _selectedGender,
                heightCm: double.tryParse(_heightCtrl.text) ?? 175,
                weightKg: double.tryParse(_weightCtrl.text) ?? 70,
                targetWeightKg: double.tryParse(_targetWeightCtrl.text) ?? 75,
                goal: _selectedGoal,
                workoutDaysPerWeek: _selectedGoal == 'gain_bulk' ? 'none' : _selectedWorkoutDays,
                workoutPlace: noWorkoutSelected ? 'none' : _selectedWorkoutPlace,
                targetMuscles: noWorkoutSelected ? const [] : _selectedTargetMuscles,
                budgetTier: _selectedBudgetTier,
                supplementPreference: _selectedSupplementMode,
                aiCoachMemory: _memoryCtrl.text,
                  city: _cityCtrl.text.trim(),
              ); bmGlobalEquipment = _selectedWorkoutPlace.toString();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(duration: const Duration(seconds: 10), 
                    content: Text(
                      'مشخصات و حافظه مربی با موفقیت در کلودفلر ذخیره شد! 🔥✅',
                    ),
                  ),
                );
                widget.onSaved?.call();
              }
            },
            icon: const Icon(Icons.check_circle_rounded),
            label: Text(
              widget.isInsidePopup
                  ? 'ثبت نهایی فرم و ورود به برنامه 🚀'
                  : 'ذخیره تغییرات پرونده بدنی و حافظه مربی ✅',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 9. ROOT APP & MAIN SHELL (WITH TOP CHANNEL BANNER ON ALL SCREENS)
// ============================================================================

class BodyModApp extends StatelessWidget {
  final BodyModController controller;

  const BodyModApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) { 
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        bmIsDarkTheme = controller.isDarkMode;
        return MaterialApp(
          navigatorKey: bmNavigatorKey,
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: BMTheme.light(),
          darkTheme: BMTheme.dark(),
          themeMode: controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: MainShellScreen(controller: controller),
        );
      },
    );
  }
}

class MainShellScreen extends StatefulWidget {
  final BodyModController controller;

  const MainShellScreen({super.key, required this.controller});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.requestAndroidNotificationPermission(context);
      bmVerifyStoreIntegrity(context);
    });
  }

  void _jumpToTab(int idx) {
    setState(() {
      _currentTab = idx;
    });
  }

  @override
  Widget build(BuildContext context) { 
    final c = widget.controller;
    final pages = [
      HomeDashboardTab(controller: c, onNavigateTab: _jumpToTab),
      WeeklyMealPlanTab(controller: c, onNavigateTab: _jumpToTab),
      WorkoutAndLivePlayerTab(controller: c, onNavigateTab: _jumpToTab),
      BodyAndAiCoachTab(controller: c, onNavigateTab: _jumpToTab),
      ProfileAndBillingTab(controller: c, onNavigateTab: _jumpToTab),
    ];

    return Scaffold(
      drawer: _buildAppDrawer(context, c),
      appBar: AppBar(
        titleSpacing: 4,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [BMColors.neonCyan, BMColors.neonGreen],
                ),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.fitness_center_rounded,
                color: Colors.black,
                size: 19,
              ),
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'بادی‌مود | BodyMod',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
            ),
          ],
        ),
        actions: [
          // نشانگر آتیش استریک (جداگانه برای آب و غذا / ورزش)
          Builder(
            builder: (_) {
              final bool isGym = _currentTab == 2;
              final st = isGym ? c.currentWorkoutStreakState : c.currentStreakState;
              final em = isGym ? c.workoutStreakEmoji : c.streakEmoji;
              final cnt = isGym ? c.workoutStreakCount : c.streakCount;
              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _showStreakPhilosophySheet(context, c),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: st == StreakVisualState.redFire
                        ? BMColors.flameOrange.withOpacity(0.18)
                        : st == StreakVisualState.blueFrozen
                        ? BMColors.electricBlue.withOpacity(0.22)
                        : Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: st == StreakVisualState.redFire
                          ? BMColors.flameOrange
                          : st == StreakVisualState.blueFrozen
                          ? BMColors.electricBlue
                          : bmTextMutedColor,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(em, style: const TextStyle(fontSize: 14.5)),
                      const SizedBox(width: 4),
                      Text(
                        '$cnt روز',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          // نشانگر سهمیه روزانه یا ورود سریع
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              if (!c.profile.isLoggedIn) {
                c.openTwoStepAuthModal(
                  context,
                  onNavigateHome: () => _jumpToTab(0),
                );
              } else {
                _jumpToTab(4);
              }
            },
            child: (!c.profile.isLoggedIn || c.profile.isAdmin)
                ? Container(
                    margin: const EdgeInsets.only(left: 10, top: 8, bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: BMColors.neonCyan.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: BMColors.neonCyan.withOpacity(0.55)),
                    ),
                    child: Row(
                      children: [
                        Text(
                          !c.profile.isLoggedIn ? '🔐' : '👑',
                          style: const TextStyle(fontSize: 13),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          !c.profile.isLoggedIn ? 'ورود' : 'VIP',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                            color: BMColors.neonCyan,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      // کادر کانال بادی‌مود (@bodymod_channel) بالای تمام صفحات قرار دارد!
      body: Column(
        children: [
          const BodyModTopChannelBanner(),
          Expanded(
            child: IndexedStack(index: _currentTab, children: pages),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: (bmIsDarkTheme = c.isDarkMode) ? BMColors.cardBorderDark
                  : BMColors.cardBorderLight,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentTab,
          onDestinationSelected: _jumpToTab,
          backgroundColor: (bmIsDarkTheme = c.isDarkMode) ? BMColors.surfaceDark
              : BMColors.surfaceLight,
          indicatorColor: BMColors.neonCyan.withOpacity(0.2),
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(
                Icons.dashboard_rounded,
                color: BMColors.neonCyan,
              ),
              label: 'داشبورد',
            ),
            NavigationDestination(
              icon: Icon(Icons.restaurant_menu_outlined),
              selectedIcon: Icon(
                Icons.restaurant_menu_rounded,
                color: BMColors.neonCyan,
              ),
              label: 'برنامه غذایی',
            ),
            NavigationDestination(
              icon: Icon(Icons.play_circle_outline_rounded),
              selectedIcon: Icon(
                Icons.play_circle_fill_rounded,
                color: BMColors.neonCyan,
              ),
              label: 'باشگاه زنده',
            ),
            NavigationDestination(
              icon: Icon(Icons.psychology_outlined),
              selectedIcon: Icon(
                Icons.psychology_rounded,
                color: BMColors.neonCyan,
              ),
              label: 'مربی و بدن',
            ),
            // فقط «پروفایل» نوشته شده (نام مدیرعامل برای کاربران عادی کاملاً حذف و مخفی شد!)
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(
                Icons.person_rounded,
                color: BMColors.neonCyan,
              ),
              label: 'پروفایل',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppDrawer(BuildContext context, BodyModController c) {
    return Drawer(
      backgroundColor: (bmIsDarkTheme = c.isDarkMode) ? BMColors.surfaceDark : Colors.white,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [bmCardColor, bmSurfaceColor],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: BMColors.neonCyan.withOpacity(0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 25,
                        backgroundColor: BMColors.neonCyan.withOpacity(0.2),
                        child: const Text('🦾', style: TextStyle(fontSize: 24)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.profile.displayName.isEmpty
                                  ? 'قهرمان بادی‌مود'
                                  : c.profile.displayName,
                              style: TextStyle(
                                color: bmTextColor,
                                fontWeight: FontWeight.w900,
                                fontSize: 15.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              c.profile.isLoggedIn
                                  ? c.profile.userKey
                                  : 'حالت آفلاین (بدون ثبت‌نام)',
                              style: TextStyle(
                                color: bmTextSubColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              value: c.isDarkMode,
              onChanged: (_) => c.toggleThemeMode(),
              secondary: Icon(
                Icons.dark_mode_rounded,
                color: BMColors.neonCyan,
              ),
              title: const Text(
                'تم تاریک نئونی (Obsidian)',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            ListTile(
              leading: Icon(
                Icons.card_giftcard_rounded,
                color: BMColors.neonGreen,
              ),
              title: const Text(
                'دعوت از دوست 🎁',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: const Text(
                '۳۰٪ تخفیف برای دوستت + ۳ روز اشتراک رایگان برای تو',
                style: TextStyle(fontSize: 11.5),
              ),
              onTap: () {
                Navigator.pop(context);
                _showReferralInviteSheet(context, c);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.people_alt_rounded,
                color: BMColors.neonCyan,
              ),
              title: const Text(
                'لیست دعوت شدگان 👥',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: const Text(
                'مشاهده اسم و تعداد دوستانی که با کد تو اومدن',
                style: TextStyle(fontSize: 11.5),
              ),
              onTap: () {
                Navigator.pop(context);
                _showInvitedUsersSheet(context, c);
              },
            ),
            const Divider(height: 24),
            ListTile(
              leading: Icon(
                Icons.apps_rounded,
                color: BMColors.purpleAccent,
              ),
              title: const Text(
                'سایر برنامه‌های ما 🚀',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: const Text(
                'ماشین‌حساب فضایی‌ها (MegaCalc) و پازل هوشمند (به زودی...)',
                style: TextStyle(fontSize: 11.5),
              ),
              onTap: () {
                Navigator.pop(context);
                _openOtherAppsModal(context);
              },
            ),
            // فقط اگر کلودفلر تایید کند که کاربر مدیرعامل است، گزینه پنل مدیرعامل نمایش داده می‌شود!
            if (c.profile.isAdmin) ...[
              const Divider(height: 24),
              ListTile(
                leading: Icon(
                  Icons.admin_panel_settings_rounded,
                  color: BMColors.whaleGold,
                ),
                title: const Text('پنل فرماندهی محرمانه مدیرعامل 👑'),
                subtitle: const Text('آمار گرافیکی، شهرها، فیلتر زنده و رادار ارورها 🔐'),
                onTap: () {
                  Navigator.pop(context);
                  _openCeoPasswordGate(context, c);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _openOtherAppsModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: bmCardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: BMColors.purpleAccent, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🚀', style: TextStyle(fontSize: 34)),
                const SizedBox(height: 6),
                Text(
                  'سایر برنامه‌های ما',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: BMColors.neonCyan,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'برنامه‌های دیگه‌مون رو هم امتحان کن:',
                  style: TextStyle(
                    fontSize: 13,
                    color: bmTextSubColor,
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: 14),
                _buildOtherAppBtn(
                  ctx,
                  'ماشین‌حساب فضایی‌ها در کافه‌بازار',
                  'ir.matinmohammadi.megacalc',
                  'bazaar',
                ),
                const SizedBox(height: 10),
                _buildOtherAppBtn(
                  ctx,
                  'ماشین‌حساب فضایی‌ها در مایکت',
                  'ir.matinmohammadi.megacalc',
                  'myket',
                ),
                const SizedBox(height: 10),
                _buildOtherAppBtn(
                  ctx,
                  'پازل هوشمند — به زودی... 🚧',
                  '',
                  '',
                  enabled: false,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(
                    'بستن پنجره ✕',
                    style: TextStyle(
                      color: bmTextSubColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOtherAppBtn(
    BuildContext ctx,
    String title,
    String pkg,
    String store, {
    bool enabled = true,
  }) {
    String? iconPath;
    if (store == 'bazaar') iconPath = 'assets/bazar.png';
    if (store == 'myket') iconPath = 'assets/myket.png';
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? Colors.white : Colors.white.withOpacity(0.5),
          foregroundColor: enabled ? Colors.black : Colors.black54,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: enabled
            ? () async {
                final url = store == 'bazaar'
                    ? 'https://cafebazaar.ir/app/$pkg'
                    : 'https://myket.ir/app/$pkg';
                await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
              }
            : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (iconPath != null)
              Opacity(
                opacity: enabled ? 1.0 : 0.6,
                child: Image.asset(
                  iconPath,
                  width: 24,
                  height: 24,
                  errorBuilder: (c, e, s) => Text('❌', style: TextStyle(fontSize: 10, color: Colors.red)),
                ),
              ),
            if (iconPath != null) const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  void _showInvitedUsersSheet(BuildContext context, BodyModController c) {
    if (!c.profile.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: const Duration(seconds: 10), content: Text('رفیق اول وارد حسابت شو تا لیست دعوت‌شدگانت رو ببینی! 🔐')),
      );
      return;
    }
    bmShowResponsiveSheet(
      context: context,
      backgroundColor: BMColors.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => FutureBuilder<http.Response>(
        future: http
            .get(
              Uri.parse('${AppConfig.serverBaseUrl}/api/referral/invited-list'),
              headers: c._authHeaders,
            )
            .timeout(const Duration(seconds: 12)),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          int totalCount = 0;
          List<String> names = [];
          String? errText;
          if (snap.hasError || !snap.hasData) {
            errText = 'خطا در ارتباط با سرور کلودفلر! اینترنتت رو چک کن 🌐';
          } else if (snap.data!.statusCode == 200) {
            try {
              final d = jsonDecode(utf8.decode(snap.data!.bodyBytes));
              if (d is Map && d['ok'] == true) {
                totalCount = (d['count'] as num?)?.toInt() ?? 0;
                final rawInv = d['invited'];
                if (rawInv is List) {
                  names = rawInv
                      .map((e) => (e is Map ? (e['name'] ?? 'رفیق ورزشکار') : e).toString())
                      .toList();
                }
              } else {
                errText = (d is Map ? (d['error'] ?? 'خطا در دریافت لیست') : 'خطا در دریافت لیست').toString();
              }
            } catch (_) {
              errText = 'خطا در خواندن اطلاعات سرور!';
            }
          } else {
            errText = 'خطا در دریافت لیست (کد ${snap.data!.statusCode})';
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text('👥🎁 ', style: TextStyle(fontSize: 22)),
                    Expanded(
                      child: Text(
                        'لیست دعوت شدگان ($totalCount نفر)',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: bmTextColor,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: Icon(Icons.close_rounded, color: bmTextSubColor),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (errText != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      errText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                    ),
                  )
                else if (names.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'هنوز کسی با کد دعوت تو ثبت‌نام و تکمیل فرم نکرده رفیق! 😅\nکد دعوتت رو بفرست برای دوستات تا هم اونا تخفیف بگیرن هم تو ۳ روز رایگان! 🚀',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: bmTextSubColor, fontSize: 13, height: 1.6),
                    ),
                  )
                else
                  ...List.generate(names.length, (i) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        color: bmSurfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: BMColors.neonCyan.withOpacity(0.35)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: BMColors.neonGreen.withOpacity(0.2),
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: BMColors.neonGreen,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              names[i],
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: bmTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showReferralInviteSheet(BuildContext context, BodyModController c) {
    if (c.profile.isLoggedIn && c.profile.userKey.isNotEmpty) {
      bmUserPhoneGlobal = c.profile.userKey;
    }
    bmShowResponsiveSheet(
      context: context,
      backgroundColor: BMColors.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          if (c.profile.isLoggedIn && c.profile.userKey.isNotEmpty) {
            bmUserPhoneGlobal = c.profile.userKey;
          }
          final myCode = bmGetMyReferralCode();
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text('🎁🤝 ', style: TextStyle(fontSize: 22)),
                    Expanded(
                      child: Text(
                        'دعوت از دوست (بُرد-بُرد!) 🔥',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: bmTextColor,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: Icon(Icons.close_rounded, color: bmTextSubColor),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'کد یا لینک دعوت خودت رو بفرست برای رفیقت:\n'
                  '• دوستت با زدن کد تو ۳۰٪ تخفیف اشتراک می‌گیره (۳۴۹,۳۰۰ تومان به جای ۴۹۹,۰۰۰ تومان) 🎉\n'
                  '• به محض اینکه دوستت با کد تو ثبت‌نام کنه و فرم مشخصاتش رو کامل کنه، ۳ روز اشتراک رایگان به حساب تو اضافه می‌شه! 🚀💎',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: bmTextSubColor,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: bmSurfaceColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BMColors.neonGreen.withOpacity(0.55)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          c.profile.isLoggedIn ? 'کد دعوت تو: $myCode' : 'اول وارد حسابت شو 🔐',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.5,
                            color: bmTextColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BMColors.neonGreen,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          if (!c.profile.isLoggedIn) {
                            Navigator.pop(ctx);
                            c.openTwoStepAuthModal(context, onNavigateHome: () => _jumpToTab(0));
                            return;
                          }
                          final inviteMsg =
                              'رفیق بیا توی برنامه بادی‌مود (مربی هوشمند بدنسازی و تغذیه)! 💪🔥\nموقع خرید اشتراک این کد دعوت (آیدی اکانت من) رو داخل برنامه وارد کن تا ۳۰٪ تخفیف بگیری (۳۴۹,۳۰۰ تومن به جای ۴۹۹,۰۰۰ تومن)! 🚀\n\nکد دعوت من (روش بزن تا کپی بشه 👇):\n`$myCode`';
                          Clipboard.setData(ClipboardData(text: inviteMsg));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(duration: const Duration(seconds: 10), 
                              content: Text('✅ کد دعوت اختصاصیت کپی شد! بفرست برای رفیقت 🤝🔥'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 15, color: Colors.black),
                        label: const Text(
                          'کپی کد دعوت 👆',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Colors.black),
                        ),
                      ),
                    ],
                  ),
                ),
                if (bmRefBonusDays > 0 || bmRefInvitedCount > 0) ...[
                  const SizedBox(height: 10),
                  Text(
                    '🏆 دوستان خریدکرده: $bmRefInvitedCount نفر | هدیه اشتراک رایگان تو: $bmRefBonusDays روز ✨',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: BMColors.neonGreen,
                    ),
                  ),
                ],

              ],
            ),
          );
        },
      ),
    );
  }

  void _showStreakPhilosophySheet(BuildContext context, BodyModController c) {
    bmShowResponsiveSheet(
      context: context,
      backgroundColor: BMColors.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'فلسفه آتیش استریک بادی‌مود 🔥💙💀',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: bmTextColor,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              c.streakStatusMessage,
              style: TextStyle(
                color: BMColors.neonCyan,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '• 🔥 آتیش قرمز/نارنجی: یعنی امروز کالری یا لیوان آبت رو ثبت کردی و استریکت داغ و فعاله!\n'
              '• 💙 آتیش آبی (یخ‌زده): یعنی امروز هنوز چیزی ثبت نکردی و آتیشت داره از سرما یخ می‌زنه!\n'
              '• 💀 جمجمه خاموش: یعنی هنوز استریکت رو روشن نکردی یا بیش از ۲۴ ساعت غیبت داشتی!',
              style: TextStyle(
                color: bmTextSubColor,
                fontSize: 13,
                height: 1.65,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BMColors.neonCyan,
                  foregroundColor: Colors.black,
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'حله رفیق! نمیذارم آتیشم یخ بزنه 🔥💪',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 10. 3-STAGE SMART AI LOCK BANNER (CONNECTED TO 2-STEP AUTH & FORM POPUP)
// ============================================================================

bool bmHideTrialWelcomeBanner = false;

class SmartAiLockBanner extends StatelessWidget {
  final BodyModController controller;
  final ValueChanged<int> onNavigateTab;

  const SmartAiLockBanner({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) { 
    final stage = controller.aiLockStage;
    if (stage == 0) {
      if (controller.profile.isFreeTrial &&
          controller.profile.hasActiveSubscription &&
          !controller.profile.isAdmin &&
          !bmHideTrialWelcomeBanner) {
        final daysLeft = controller.profile.subscriptionDaysRemaining;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [BMColors.neonGreen.withOpacity(0.2), bmCardColor],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: BMColors.neonGreen, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('🎉🎁 ', style: TextStyle(fontSize: 20)),
                  Expanded(
                    child: Text(
                      'دمت گرم رفیق، ثبت‌نامت با موفقیت انجام شد 👏',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14.5,
                        color: BMColors.neonGreen,
                      ),
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'بستن',
                    onPressed: () {
                      bmHideTrialWelcomeBanner = true;
                      controller.notifyListeners();
                    },
                    icon: Icon(Icons.close_rounded, size: 20, color: bmTextSubColor),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                '۳ روز اشتراک رایگان بهت تعلق گرفت 😍 (باقی‌مانده: $daysLeft روز)\nمیتونی از همه امکانات هوش مصنوعی هم استفاده کنی، ولی بعد از تموم شدن باید اشتراک بخری 😂',
                style: TextStyle(fontSize: 12.8, height: 1.55, color: bmTextColor),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BMColors.neonGreen,
                    side: BorderSide(color: BMColors.neonGreen),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => onNavigateTab(4),
                  icon: const Icon(Icons.workspace_premium_rounded, size: 18),
                  label: const Text(
                    'مشاهده وضعیت اشتراک 💎',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        );
      }
      return const SizedBox.shrink();
    }

    String title = '';
    String subtitle = '';
    String btnText = '';
    IconData icon = Icons.lock_outline_rounded;
    Color accent = BMColors.neonCyan;

    if (stage == 1) {
      title = 'قفل مرحله ۱ از ۳: ثبت‌نام و ورود به حساب 🔐';
      subtitle =
          'بخش‌های آفلاین کاملاً باز هستن رفیق! اما برای دسترسی به هوش مصنوعی، اول با گوگل یا شماره موبایل وارد شو.';
      btnText = 'ورود با گوگل یا شماره موبایل 🚀';
      icon = Icons.login_rounded;
      accent = BMColors.neonCyan;
    } else if (stage == 2) {
      title = 'قفل مرحله ۲ از ۳: تکمیل فرم مشخصات بدنی 📋';
      subtitle =
          'ایول وارد شدی! حالا قد، وزن، تاریخ تولد و هدفت رو پر کن تا قفل مرحله دوم باز بشه (حافظه هوش مصنوعی کاملاً اختیاریه).';
      btnText = 'باز کردن فرم مشخصات بدنی ✍️';
      icon = Icons.assignment_ind_rounded;
      accent = BMColors.warningAmber;
    } else {
      title = 'قفل مرحله ۳ از ۳: فعال‌سازی اشتراک ۱ ماهه (۴۹۹ هزار تومن) 💎';
      subtitle =
          'ورود و فرمت تایید شد! برای باز شدن کامل هوش مصنوعی، اشتراک ۱ ماهه رو فعال کن (کد تخفیف رو هم از @bodymod_channel بردار!).';
      btnText = 'مشاهده و فعال‌سازی اشتراک 🔥';
      icon = Icons.workspace_premium_rounded;
      accent = BMColors.neonGreen;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [accent.withOpacity(0.18), bmCardColor],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withOpacity(0.65), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14.2,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(subtitle, style: const TextStyle(fontSize: 12.8, height: 1.5)),
          const SizedBox(height: 11),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                if (stage == 1) {
                  await controller.openTwoStepAuthModal(
                    context,
                    onNavigateHome: () => onNavigateTab(0),
                  );
                } else if (stage == 2) {
                  await controller.openRegistrationProfileFormPopup(context);
                } else {
                  onNavigateTab(4);
                }
              },
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: Text(
                btnText,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 11. TAB 1: HOME DASHBOARD & COMPREHENSIVE GRANULAR FOOD BANK
// ============================================================================

class HomeDashboardTab extends StatefulWidget {
  final BodyModController controller;
  final ValueChanged<int> onNavigateTab;

  const HomeDashboardTab({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  @override
  State<HomeDashboardTab> createState() => _HomeDashboardTabState();
}

class _HomeDashboardTabState extends State<HomeDashboardTab> {
  final TextEditingController _foodAiQueryCtrl = TextEditingController();
  final TextEditingController _bankSearchCtrl = TextEditingController();
  String _selectedCategory = 'همه 🌟';
  final ImagePicker _picker = ImagePicker();
  Map<String, dynamic>? _lastAiFoodResult;
  bool _aiFoodEditUsed = false;

  @override
  void dispose() {
    _foodAiQueryCtrl.dispose();
    _bankSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFoodPhotoAndAnalyze(ImageSource source) async { if (!bmTryAcquireAiCooldown(context)) return;
    final c = widget.controller;
    if (c.aiLockStage != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: const Duration(seconds: 10), 
          content: Text(
            'رفیق برای آنالیز تصویری غذا با هوش مصنوعی، اول قفل ۳ مرحله‌ای رو باز کن! 🔐📸',
          ),
        ),
      );
      return;
    }

    final online = await c.ensureOnlineOrShowEarthBurn(context);
    if (!online) return;

    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 78,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final b64 = base64Encode(bytes);
      if (!mounted) return;
      final noteCtrl = TextEditingController(text: _foodAiQueryCtrl.text.trim());
      final userNote = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text(
            'توضیح اختیاری برای دقت بیشتر 📸✨',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5),
          ),
          content: TextField(
            controller: noteCtrl,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'مثلاً: سوپ خونگیه، مرغش زیاده، نون بربریه... (خالی بذاری هم مشکلی نیست)',
              hintMaxLines: 3,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text('بیخیال'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, noteCtrl.text.trim()),
              child: const Text('آنالیز کن 🚀'),
            ),
          ],
        ),
      );
      if (userNote == null || !mounted) return;
      final res = await c.analyzeFoodWithAi(
        context,
        foodDescription: userNote.isEmpty ? 'عکس وعده غذایی' : userNote,
        base64Image: b64,
      );
      if (res != null && mounted) {
        setState(() { _lastAiFoodResult = res; _aiFoodEditUsed = false; });
      }
    } catch (_) {}
  }

  // پنجره انتخاب واحد (عدد، قاشق غذاخوری، قاشق مرباخوری، کف دست، پیاله، کاسه، بشقاب، لیوان...) و مقدار دقیق
  void _showGranularPortionSelectorSheet(
    BuildContext context,
    FoodBankUnitItem item,
  ) {
    final c = widget.controller;
    final Map<String, double> unitMap = item.alternateUnitsMultiplier.isNotEmpty
        ? item.alternateUnitsMultiplier
        : {
            item.baseUnitName: 1.0,
            'نصف ${item.baseUnitName}': 0.5,
            '۲ ${item.baseUnitName}': 2.0,
            '۳ ${item.baseUnitName}': 3.0,
          };

    String chosenUnit = unitMap.keys.first;
    double chosenQty = 1.0;
    final List<double> presetQuantities = [
      0.5,
      1.0,
      1.5,
      2.0,
      3.0,
      4.0,
      5.0,
      6.0,
      8.0,
      10.0,
      12.0,
    ];

    bmShowResponsiveSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: BMColors.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final double unitMult = unitMap[chosenUnit] ?? 1.0;
          final double totalFactor = unitMult * chosenQty;
          final int finalCal = (item.caloriesPerUnit * totalFactor).round();
          final int finalProt = (item.proteinPerUnit * totalFactor).round();
          final int finalCarbs = (item.carbsPerUnit * totalFactor).round();
          final int finalFat = (item.fatPerUnit * totalFactor).round();

          final String qtyStr = chosenQty == chosenQty.roundToDouble()
              ? chosenQty.toInt().toString()
              : chosenQty.toString();

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(item.emoji, style: const TextStyle(fontSize: 30)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: bmTextColor,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '۱. واحد اندازه‌گیری رو انتخاب کن (از کمترین واحد تا پرس کامل):',
                  style: TextStyle(fontSize: 12.5, color: bmTextSubColor),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: unitMap.keys.map((uName) {
                    final selected = uName == chosenUnit;
                    return ChoiceChip(
                      selected: selected,
                      selectedColor: BMColors.neonCyan,
                      label: Text(
                        uName,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          color: selected ? Colors.black : bmTextColor,
                        ),
                      ),
                      onSelected: (_) =>
                          setSheetState(() => chosenUnit = uName),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Text(
                  '۲. چقدر از این واحد خوردی؟ (تعداد / ضریب):',
                  style: TextStyle(fontSize: 12.5, color: bmTextSubColor),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: presetQuantities.map((q) {
                    final selected = q == chosenQty;
                    final label = q == 0.5
                        ? 'نصف (0.5)'
                        : q == q.roundToDouble()
                        ? '${q.toInt()}'
                        : '$q';
                    return ChoiceChip(
                      selected: selected,
                      selectedColor: BMColors.neonGreen,
                      label: Text(
                        label,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          color: selected ? Colors.black : bmTextColor,
                        ),
                      ),
                      onSelected: (_) => setSheetState(() => chosenQty = q),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BMColors.neonCyan.withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _miniNutrient('🔥 کالری', '$finalCal kcal'),
                      _miniNutrient('🥩 پروتئین', '${finalProt}g'),
                      _miniNutrient('🍚 کربو', '${finalCarbs}g'),
                      _miniNutrient('🥑 چربی', '${finalFat}g'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BMColors.neonGreen,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      c.addFoodLog(
                        title: '${item.title} ($qtyStr $chosenUnit)',
                        calories: finalCal,
                        proteinG: finalProt,
                        carbsG: finalCarbs,
                        fatG: finalFat,
                        emoji: item.emoji,
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(duration: const Duration(seconds: 10), 
                          content: Text(
                            '${item.emoji} «$qtyStr $chosenUnit ${item.title}» ($finalCal کالری) ثبت شد رفیق! 🔥',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_task_rounded),
                    label: Text(
                      '➕ خوردم! ثبت $qtyStr $chosenUnit ($finalCal کالری)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _miniNutrient(String label, String val) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: bmTextSubColor)),
        const SizedBox(height: 3),
        Text(
          val,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 13,
            color: BMColors.neonCyan,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) { 
    final c = widget.controller;
    final macros = c.profile.recommendedMacros;
    final targetCal = macros['calories'] ?? 2200;
    final consumedCal = c.todayCaloriesConsumed;
    final calRatio = (consumedCal / math.max(1, targetCal)).clamp(0.0, 1.0);

    final allBankItems = [
      ...c.customUserFoods,
      ...ComprehensiveFoodBankCatalog.allItems,
    ];
    final searchQ = _bankSearchCtrl.text.trim();
    final filteredBank = allBankItems.where((item) {
      final matchCat =
          _selectedCategory == 'همه 🌟' || item.category == _selectedCategory;
      final matchSearch =
          searchQ.isEmpty ||
          item.title.contains(searchQ) ||
          item.category.contains(searchQ);
      return matchCat && matchSearch;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 95),
      children: [
        // کارت وضعیت آتیش استریک (🔥 / 💙 / 💀)
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: c.currentStreakState == StreakVisualState.redFire
                  ? (bmIsDarkTheme ? [const Color(0xFF431407), bmSurfaceColor] : [const Color(0xFFFFEDD5), bmCardColor])
                  : c.currentStreakState == StreakVisualState.blueFrozen
                  ? (bmIsDarkTheme ? [const Color(0xFF0C4A6E), bmSurfaceColor] : [const Color(0xFFE0F2FE), bmCardColor])
                  : [bmSurfaceColor, bmCardColor],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: c.currentStreakState == StreakVisualState.redFire
                  ? BMColors.flameOrange
                  : c.currentStreakState == StreakVisualState.blueFrozen
                  ? BMColors.electricBlue
                  : bmBorderColor,
            ),
          ),
          child: Row(
            children: [
              Text(c.streakEmoji, style: const TextStyle(fontSize: 36)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'استریک آب و غذا: ${c.streakCount} روز پیوسته',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: bmTextColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      c.streakStatusMessage,
                      style: TextStyle(
                        fontSize: 12.2,
                        color: bmTextSubColor,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // حلقه کالری و درشت‌مغذی‌های امروز
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 92,
                      height: 92,
                      child: CircularProgressIndicator(
                        value: calRatio,
                        strokeWidth: 9,
                        backgroundColor: bmBorderColor,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          BMColors.neonCyan,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$consumedCal',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 19,
                            color: BMColors.neonCyan,
                          ),
                        ),
                        Text(
                          'از $targetCal',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [
                    _buildMacroBar(
                      label: 'پروتئین 🥩',
                      current: c.todayProteinConsumed,
                      target: macros['protein'] ?? 140,
                      color: BMColors.neonGreen,
                    ),
                    const SizedBox(height: 9),
                    _buildMacroBar(
                      label: 'کربوهیدرات 🍚',
                      current: c.todayCarbsConsumed,
                      target: macros['carbs'] ?? 220,
                      color: BMColors.electricBlue,
                    ),
                    const SizedBox(height: 9),
                    _buildMacroBar(
                      label: 'چربی سالم 🥑',
                      current: c.todayFatConsumed,
                      target: macros['fat'] ?? 65,
                      color: BMColors.warningAmber,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ردیاب لیوان آب روزانه
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            children: [
              const Text('💧', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'آب روزانه: ${c.todayWaterGlasses} از ${c.targetWaterGlasses} لیوان',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'ثبت آب کاملاً آفلاین کار می‌کنه و استریکت رو روشن نگه می‌داره!',
                      style: TextStyle(fontSize: 11.5, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => c.updateWaterGlasses(-1),
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BMColors.electricBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => c.updateWaterGlasses(1),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('۱ لیوان'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // بنر قفل ۳ مرحله‌ای هوش مصنوعی
        SmartAiLockBanner(
          controller: c,
          onNavigateTab: widget.onNavigateTab,
        ),

        // کالری‌شمار هوشمند با هوش مصنوعی (عکس غذا یا نام غذا)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: BMColors.neonCyan.withOpacity(0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Text('📸🤖 ', style: TextStyle(fontSize: 19)),
                  Expanded(
                    child: Text(
                      'کالری‌شمار هوشمند AI (با عکس یا توضیح غذا)',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _foodAiQueryCtrl,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'با جزئیات بنویس (برای غذاهای مایع ترجیحاً عکس بفرست 🍲📸)',
                  hintMaxLines: 3,
                  prefixIcon: Icon(Icons.fastfood_rounded),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BMColors.neonCyan,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: (c.isLoadingAi || (!c.profile.isAdmin && c.remainingFoodTextQuota <= 0))
                          ? null
                          : () async {
                              final txt = _foodAiQueryCtrl.text.trim();
                              if (txt.isEmpty) return;
                              final res = await c.analyzeFoodWithAi(
                                context,
                                foodDescription: txt,
                              );
                              if (res != null && mounted) {
                                setState(() { _lastAiFoodResult = res; _aiFoodEditUsed = false; });
                              }
                            },
                      icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                      label: Text(
                        (!c.profile.isAdmin && c.remainingFoodTextQuota <= 0)
                            ? 'سهمیه‌ت تموم شده رفیق 😉'
                            : 'آنالیز با هوش مصنوعی (${c.profile.isAdmin ? "∞" : "${c.remainingFoodTextQuota}/${c.maxFoodTextQuota}"})',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: (!c.profile.isAdmin && c.remainingFoodPhotoQuota <= 0)
                        ? 'سهمیه‌ت تموم شده رفیق 😉'
                        : 'عکس غذا (${c.profile.isAdmin ? "∞" : "${c.remainingFoodPhotoQuota}/${c.maxFoodPhotoQuota}"})',
                    onPressed: (c.isLoadingAi || (!c.profile.isAdmin && c.remainingFoodPhotoQuota <= 0))
                        ? null
                        : () => _pickFoodPhotoAndAnalyze(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_rounded),
                  ),
                  IconButton.filledTonal(
                    tooltip: (!c.profile.isAdmin && c.remainingFoodPhotoQuota <= 0)
                        ? 'سهمیه‌ت تموم شده رفیق 😉'
                        : 'گالری غذا (${c.profile.isAdmin ? "∞" : "${c.remainingFoodPhotoQuota}/${c.maxFoodPhotoQuota}"})',
                    onPressed: (c.isLoadingAi || (!c.profile.isAdmin && c.remainingFoodPhotoQuota <= 0))
                        ? null
                        : () => _pickFoodPhotoAndAnalyze(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_rounded),
                  ),
                ],
              ),
              if (_lastAiFoodResult != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: BMColors.neonGreen.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BMColors.neonGreen),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '✅ ${_lastAiFoodResult!['title']} (در غذاهای سفارشی ذخیره شد 💾)',
                              style: const TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                          IconButton(
                            tooltip: _aiFoodEditUsed
                                ? 'ویرایش این مورد انجام شده ✅'
                                : 'اصلاح تشخیص هوش مصنوعی (۱ بار مجاز) ✏️',
                            onPressed: (_aiFoodEditUsed || c.isLoadingAi)
                                ? null
                                : () async {
                                    final editCtrl = TextEditingController();
                                    final fixText = await showDialog<String>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text('اصلاح تشخیص غذا ✏️', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                                        content: TextField(
                                          controller: editCtrl,
                                          maxLines: 2,
                                          decoration: const InputDecoration(
                                            hintText: 'مثلاً: این نون بربریه نه سنگک، یا مرغش بیشتره...',
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(ctx),
                                            child: const Text('بیخیال'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () => Navigator.pop(ctx, editCtrl.text.trim()),
                                            child: const Text('اصلاح کن 🚀'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (fixText == null || fixText.isEmpty || !mounted) return;
                                    final prevTitle = _lastAiFoodResult!['title'] ?? '';
                                    final res = await c.analyzeFoodWithAi(
                                      context,
                                      foodDescription: 'تشخیص قبلی: $prevTitle | اصلاح کاربر: $fixText (لطفاً ماکروها و کالری را دقیقاً طبق اصلاح کاربر دوباره حساب کن)',
                                    );
                                    if (res != null && mounted) {
                                      setState(() {
                                        _lastAiFoodResult = res;
                                        _aiFoodEditUsed = true;
                                      });
                                    }
                                  },
                            icon: Icon(
                              Icons.edit_rounded,
                              size: 20,
                              color: _aiFoodEditUsed ? Colors.grey : BMColors.neonCyan,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.28),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: BMColors.neonGreen.withOpacity(0.35)),
                        ),
                        child: Text(
                          '🔥 ${_lastAiFoodResult!['calories']} کالری  |  💪 پروتئین: ${_lastAiFoodResult!['proteinG']}g  |  🍞 کربوهیدرات: ${_lastAiFoodResult!['carbsG']}g  |  🥑 چربی: ${_lastAiFoodResult!['fatG']}g',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: BMColors.neonGreen),
                        ),
                      ),
                      if ((_lastAiFoodResult!['coachTip'] ?? '').toString().trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          _lastAiFoodResult!['coachTip'].toString(),
                          style: TextStyle(fontSize: 12, color: bmTextSubColor, height: 1.45),
                        ),
                      ],
                      const SizedBox(height: 6),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: BMColors.neonGreen,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () {
                            c.addFoodLog(
                              title: _lastAiFoodResult!['title'].toString(),
                              calories:
                                  (_lastAiFoodResult!['calories'] as num)
                                      .toInt(),
                              proteinG:
                                  (_lastAiFoodResult!['proteinG'] as num)
                                      .toInt(),
                              carbsG:
                                  (_lastAiFoodResult!['carbsG'] as num).toInt(),
                              fatG: (_lastAiFoodResult!['fatG'] as num).toInt(),
                              emoji: '🤖',
                            );
                            setState(() {
                              _lastAiFoodResult = null;
                              _foodAiQueryCtrl.clear();
                            });
                          },
                          child: const Text(
                            '➕ خوردم! ثبت در کالری امروز',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (c.customAiFoods.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: bmCardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: BMColors.neonCyan.withOpacity(0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🍽️', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'غذاهای سفارشی من (رایگان و آفلاین ⚡)',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          color: BMColors.neonCyan,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'هر غذایی با هوش مصنوعی آنالیز کنی اینجا و روی کلودفلر ذخیره می‌شه؛ دفعات بعد رایگان و حتی بدون اینترنت ثبتش کن!',
                  style: TextStyle(fontSize: 11.5, color: bmTextSubColor),
                ),
                const SizedBox(height: 10),
                ...c.customAiFoods.map((food) {
                  final title = (food['title'] ?? '').toString();
                  final cal = (food['calories'] as num?)?.toInt() ?? 0;
                  final pro = (food['proteinG'] as num?)?.toInt() ?? 0;
                  final carb = (food['carbsG'] as num?)?.toInt() ?? 0;
                  final fat = (food['fatG'] as num?)?.toInt() ?? 0;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: bmSurfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: bmBorderColor),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$cal کالری | پ: ${pro}g • ک: ${carb}g • چ: ${fat}g',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: bmTextSubColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'حذف',
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: 19,
                            color: bmTextSubColor,
                          ),
                          onPressed: () => c.removeCustomAiFood(title),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: BMColors.neonGreen,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            minimumSize: const Size(0, 34),
                          ),
                          onPressed: () {
                            c.addFoodLog(
                              title: title,
                              calories: cal,
                              proteinG: pro,
                              carbsG: carb,
                              fatG: fat,
                              emoji: '🍽️',
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(duration: const Duration(seconds: 10), 
                                content: Text('✅ «$title» ($cal کالری) به صورت رایگان ثبت شد!'),
                              ),
                            );
                          },
                          child: const Text(
                            '➕ خوردم',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // بانک جامع تمام غذاها، خوراکی‌ها، میوه‌ها، آجیل، نوشیدنی‌ها و دسرها با کوچک‌ترین واحد ممکن!
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '🥘 بانک جامع غذاها، خوراکی‌ها، نوشیدنی‌ها و تنقلات',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              ),
              const SizedBox(height: 4),
              const Text(
                'هر خوراکی با کوچک‌ترین واحد ممکن (عدد، قاشق مرباخوری، قاشق غذاخوری، کف دست، برش، لیوان، پیاله، کاسه...) تعریف شده؛ روی «➕ انتخاب مقدار» بزن تا دقیق ثبتش کنی! 👇',
                style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.45),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _bankSearchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText:
                      'جستجوی سریع خوراکی (مثلاً: تخم‌مرغ، قورمه‌سبزی، خرما، شیره انگور و شیره خرما، پیتزا...)',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _bankSearchCtrl.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _bankSearchCtrl.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.clear_rounded),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ComprehensiveFoodBankCatalog.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (context, idx) {
                    final cat = ComprehensiveFoodBankCatalog.categories[idx];
                    final selected = cat == _selectedCategory;
                    return ChoiceChip(
                      selected: selected,
                      selectedColor: BMColors.neonCyan,
                      label: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: selected ? Colors.black : null,
                        ),
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              ...filteredBank.map(
                (item) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: bmIsDarkTheme ? Colors.white.withOpacity(0.03) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: bmBorderColor),
                  ),
                  child: Row(
                    children: [
                      Text(item.emoji, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'واحد پایه: ۱ ${item.baseUnitName} = ${item.caloriesPerUnit} کالری (پروتئین: ${item.proteinPerUnit}g)',
                              style: const TextStyle(
                                fontSize: 11.2,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BMColors.neonGreen.withOpacity(0.18),
                          foregroundColor: BMColors.neonGreen,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 8,
                          ),
                        ),
                        onPressed: () =>
                            _showGranularPortionSelectorSheet(context, item),
                        child: const Text(
                          '➕ خوردم',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        if (c.todayFoodLogs.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📋 خوراکی‌های ثبت‌شده امروز شما:',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
                ),
                const SizedBox(height: 8),
                ...c.todayFoodLogs.map(
                  (log) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Text(
                      log.emoji,
                      style: const TextStyle(fontSize: 22),
                    ),
                    title: Text(
                      log.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      'ساعت ${log.timeLabel} • ${log.calories} کالری (پروتئین: ${log.proteinG}g)',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: BMColors.dangerRed,
                      ),
                      onPressed: () => c.removeFoodLog(log.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMacroBar({
    required String label,
    required int current,
    required int target,
    required Color color,
  }) {
    final ratio = (current / math.max(1, target)).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 11.5)),
            Text(
              '${current}g / ${target}g',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: bmBorderColor,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 12. TAB 2: 7-DAY AI MEAL PLAN (EMPTY BY DEFAULT, DIVERSE ON AI REQUEST)
// ============================================================================

class WeeklyMealPlanTab extends StatelessWidget {
  final BodyModController controller;
  final ValueChanged<int> onNavigateTab;

  const WeeklyMealPlanTab({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) { 
    final c = controller;
    final currentDayName = BodyModController.weekDays[c.selectedDayIndex];
    final daySlots = c.weeklyMealPlan[currentDayName] ?? [];
    final bool hasPlan = c.weeklyMealPlan.isNotEmpty;
    final bool canAccessMeal = c.profile.isAdmin ||
        (c.profile.isLoggedIn && c.profile.hasActiveSubscription);
    final bool mealQuotaExhausted =
        !c.profile.isAdmin && c.remainingMealPlanQuota <= 0;

    if (!canAccessMeal || !hasPlan) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 95),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: bmCardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: BMColors.neonCyan.withOpacity(0.45)),
            ),
            child: Column(
              children: [
                Text(
                  !canAccessMeal ? '🔒🥗' : '🥗🤖',
                  style: const TextStyle(fontSize: 42),
                ),
                const SizedBox(height: 12),
                Text(
                  !canAccessMeal
                      ? 'برنامه غذایی قفله رفیق!'
                      : 'هنوز برنامه غذایی اختصاصیت رو دریافت نکردی!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15.5,
                    color: bmTextColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  !canAccessMeal
                      ? 'برای دریافت برنامه غذایی ۷ روزه متنوع با هوش مصنوعی، اول از تب پروفایل وارد حسابت شو و اشتراکت رو فعال کن! 💪🔥'
                      : 'روی دکمه زیر بزن تا مربی هوشمند بر اساس هدف، بودجه و حافظه مربی تو، برنامه غذایی ۷ روزه اختصاصی این هفته‌ت رو بسازه (سهمیه: هفته‌ای ۱ بار).',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: bmTextSubColor,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BMColors.neonCyan,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: (!canAccessMeal ||
                            mealQuotaExhausted ||
                            c.isLoadingAi)
                        ? null
                        : () async {
                            final ok = await c.requestAiWeeklyMealPlan(context);
                            if (ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(duration: const Duration(seconds: 10), 
                                  content: Text(
                                    'برنامه غذایی ۷ روزه اختصاصیت ساخته شد! 🔥🥗',
                                  ),
                                ),
                              );
                            }
                          },
                    icon: c.isLoadingAi
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : const Icon(Icons.restaurant_menu_rounded, size: 19),
                    label: Text(
                      !canAccessMeal
                          ? 'ابتدا وارد شو و اشتراک رو فعال کن 🔒'
                          : (mealQuotaExhausted
                              ? 'سهمیه‌ت تموم شده رفیق 😉'
                              : (c.isLoadingAi
                                  ? 'در حال ساخت برنامه غذایی... ⏳'
                                  : 'دریافت/تمدید برنامه غذایی')),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 95),
      children: [
        SmartAiLockBanner(
          controller: c,
          onNavigateTab: onNavigateTab,
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [bmSurfaceColor, bmCardColor],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: BMColors.neonCyan.withOpacity(0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('🥗📅 ', style: TextStyle(fontSize: 22)),
                  Expanded(
                    child: Text(
                      'برنامه غذایی ۷ روزه متنوع با هوش مصنوعی',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                        color: bmTextColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'هدف: ${AppConfig.goalLabel(c.profile.goal)} • بودجه: ${AppConfig.budgetLabel(c.profile.budgetTier)}',
                style: TextStyle(fontSize: 12, color: bmTextSubColor),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BMColors.neonCyan,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: (c.isLoadingAi || (!c.profile.isAdmin && c.remainingMealPlanQuota <= 0))
                      ? null
                      : () async {
                          final ok = await c.requestAiWeeklyMealPlan(context);
                          if (ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(duration: const Duration(seconds: 10), 
                                content: Text(
                                  'برنامه غذایی ۷ روزه کاملاً متنوع (شنبه تا جمعه) بر اساس بودجه و اطلاعاتت ساخته شد! 🔥🥗',
                                ),
                              ),
                            );
                          }
                        },
                  icon: c.isLoadingAi
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Icon(Icons.auto_awesome_rounded, size: 19),
                  label: Text(
                    (!c.profile.isAdmin && c.remainingMealPlanQuota <= 0)
                        ? 'سهمیه‌ت تموم شده رفیق 😉'
                        : (hasPlan
                            ? 'دریافت/تمدید برنامه غذایی'
                            : 'دریافت/تمدید برنامه غذایی'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // اگر کاربر هنوز درخواست برنامه نداده است، برنامه پیش‌فرض نمایش داده نمی‌شود!
        if (!hasPlan)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: const Column(
              children: [
                Text('🍽️🤖', style: TextStyle(fontSize: 44)),
                SizedBox(height: 12),
                Text(
                  'هنوز برنامه غذایی هوشمندت رو دریافت نکردی رفیق!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                ),
                SizedBox(height: 8),
                Text(
                  'ما هیچ برنامه تکراری و پیش‌فرضی برات نمی‌ذاریم! بعد از باز کردن قفل ۳ مرحله‌ای، روی دکمه بالا بزن تا هوش مصنوعی بر اساس بودجه ماهانه، هدف و حافظه مربی، ۷ روز غذای کاملاً متفاوت و متنوع برات بچینه! 🔥💪',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.8,
                    color: Colors.grey,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          )
        else ...[
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: BodyModController.weekDays.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final day = BodyModController.weekDays[idx];
                final selected = idx == c.selectedDayIndex;
                return ChoiceChip(
                  selected: selected,
                  selectedColor: BMColors.neonCyan,
                  label: Text(
                    day,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: selected ? Colors.black : null,
                    ),
                  ),
                  onSelected: (_) {
                    c.selectedDayIndex = idx;
                    c.notifyListeners();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(daySlots.length, (slotIdx) {
            final slot = daySlots[slotIdx];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: slot.isEatenToday
                      ? BMColors.neonGreen
                      : Theme.of(context).dividerColor,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(slot.emoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          slot.mealType,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.8,
                            color: BMColors.neonCyan,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: BMColors.flameOrange.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${slot.calories} kcal',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 11.5,
                            color: BMColors.flameOrange,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    slot.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '💡 ${slot.ingredientsTip}',
                    style: const TextStyle(fontSize: 11.8, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '🥩 پروتئین: ${slot.proteinG}g | 🍚 کربو: ${slot.carbsG}g | 🥑 چربی: ${slot.fatG}g',
                          style: TextStyle(
                            fontSize: 11.2,
                            color: bmTextSubColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: slot.isEatenToday
                              ? BMColors.neonGreen
                              : BMColors.neonCyan.withOpacity(0.18),
                          foregroundColor: slot.isEatenToday
                              ? Colors.black
                              : BMColors.neonCyan,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                        ),
                        onPressed: () {
                          c.markMealSlotAsEaten(currentDayName, slotIdx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(duration: const Duration(seconds: 10), 
                              content: Text(
                                'نوش جونت رفیق! «${slot.mealType}» به کالری امروزت اضافه شد 🔥😋',
                              ),
                            ),
                          );
                        },
                        icon: Icon(
                          slot.isEatenToday
                              ? Icons.check_circle_rounded
                              : Icons.add_rounded,
                          size: 16,
                        ),
                        label: Text(
                          slot.isEatenToday ? 'ثبت شد ✅' : '➕ خوردم',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  StatefulBuilder(
                    builder: (mCtx, setVoteState) {
                      final fKey = '${slot.mealType}_${slot.title}';
                      final int vote = _bmMealVotes[fKey] ?? 0;
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              if ((_bmMealVotes[fKey] ?? 0) == 1) {
                                _bmMealVotes[fKey] = 0;
                              } else {
                                _bmHandleMealVote(mCtx, fKey, 1, onNavigateTab, controller: c);
                                _bmMealVotes[fKey] = 1;
                              }
                              setVoteState(() {});
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: vote == 1 ? const Color(0xFF00C896).withOpacity(0.2) : Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: vote == 1 ? const Color(0xFF00C896) : Colors.white24,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    vote == 1 ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined,
                                    size: 15,
                                    color: vote == 1 ? const Color(0xFF00C896) : Colors.grey,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'عالی بود',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: vote == 1 ? const Color(0xFF00C896) : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              if ((_bmMealVotes[fKey] ?? 0) == -1) {
                                _bmMealVotes[fKey] = 0;
                              } else {
                                _bmHandleMealVote(mCtx, fKey, -1, onNavigateTab, controller: c);
                                _bmMealVotes[fKey] = -1;
                              }
                              setVoteState(() {});
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: vote == -1 ? Colors.redAccent.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: vote == -1 ? Colors.redAccent : Colors.white24,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    vote == -1 ? Icons.thumb_down_alt_rounded : Icons.thumb_down_alt_outlined,
                                    size: 15,
                                    color: vote == -1 ? Colors.redAccent : Colors.grey,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'دوست نداشتم',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: vote == -1 ? Colors.redAccent : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}

// ============================================================================
// 13. TAB 3: LIVE STEP-BY-STEP WORKOUT PLAYER & SMART REST WARNINGS
// ============================================================================

class WorkoutAndLivePlayerTab extends StatefulWidget {
  final BodyModController controller;
  final ValueChanged<int> onNavigateTab;

  const WorkoutAndLivePlayerTab({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  @override
  State<WorkoutAndLivePlayerTab> createState() =>
      _WorkoutAndLivePlayerTabState();
}

class _WorkoutAndLivePlayerTabState extends State<WorkoutAndLivePlayerTab> {
  int _activeStepIndex = 0;
  int _currentSet = 1;
  String? _previewPhase;
  bool _isResting = false;
  int _restElapsedSeconds = 0;
  Timer? _restTimer;
  String? _restCoachWarning;

  @override
  void dispose() {
    _restTimer?.cancel();
    super.dispose();
  }

  void _startRestTimer() {
    _restTimer?.cancel();
    setState(() {
      _isResting = true;
      _restElapsedSeconds = 0;
      _restCoachWarning = null;
    });
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _restElapsedSeconds += 1;
        if (_restElapsedSeconds > 120) {
          _restCoachWarning =
              '❄️ هشدار سرد شدن بدن: رفیق بیشتر از ۲ دقیقه استراحت کردی! ضربان قلبت افتاده و پمپ عضلاتت داره می‌خوابه؛ سریع ست بعدی رو شروع کن! 🔥💪';
        }
      });
    });
  }

  void _finishRestAndProceed(WorkoutExerciseStep currentStep) {
    final rested = _restElapsedSeconds;
    _restTimer?.cancel();

    String? warning;
    if (rested < 20) {
      warning =
          '⚠️ هشدار تجمع اسید لاکتیک: کمتر از ۲۰ ثانیه ($rested ثانیه) استراحت کردی قهرمان! ذخایر ATP عضلت هنوز پر نشده و وسط ست بعدی کم میاری؛ حداقل ۳۰ تا ۶۰ ثانیه نفس عمیق بکش! 🫁';
    } else if (rested > 120) {
      warning =
          '❄️ استراحتت طولانی شد ($rested ثانیه)؛ حواست باشه بین ست‌ها بدنت سرد نشه! 😂🔥';
    }

    setState(() {
      _isResting = false;
      _restCoachWarning = warning;
      if (_currentSet < currentStep.sets) {
        _currentSet += 1;
      } else {
        if (_activeStepIndex < widget.controller.workoutSteps.length - 1) {
          _activeStepIndex += 1;
          _currentSet = 1;
        } else {
          _activeStepIndex = 0;
          _currentSet = 1;
          widget.controller.markTodayWorkoutCompleted();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(duration: const Duration(seconds: 10), 
              content: Text(
                'دمت گرم قهرمان! کل تمرین امروز رو ترکوندی و آتیش استریک ورزشت روشن شد! 🏆🔥💪',
              ),
            ),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) { 
    final c = widget.controller;
    final steps = c.workoutSteps;
    if (steps.isEmpty) return const SizedBox.shrink();

    final safeIdx = _activeStepIndex.clamp(0, steps.length - 1);
    final activeStep = steps[safeIdx];

    Color phaseColor = BMColors.neonCyan;
    if (activeStep.phase == 'warmup') {
      phaseColor = BMColors.flameOrange;
    } else if (activeStep.phase == 'cooldown') {
      phaseColor = BMColors.electricBlue;
    }

    final bool canAccessGym = c.profile.isAdmin ||
        (c.profile.isLoggedIn && c.profile.hasActiveSubscription);
    final bool noWorkoutInForm =
        bmGlobalDaysPerWeek <= 0 || c.profile.workoutDaysPerWeek == 'none';
    final bool gymQuotaExhausted =
        !c.profile.isAdmin && bmIsWorkoutQuotaExhausted();

    Widget buildWorkoutStreakCard() {
      final st = c.currentWorkoutStreakState;
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: st == StreakVisualState.redFire
                ? (bmIsDarkTheme ? [const Color(0xFF431407), bmSurfaceColor] : [const Color(0xFFFFEDD5), bmCardColor])
                : st == StreakVisualState.blueFrozen
                ? (bmIsDarkTheme ? [const Color(0xFF0C4A6E), bmSurfaceColor] : [const Color(0xFFE0F2FE), bmCardColor])
                : [bmSurfaceColor, bmCardColor],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: st == StreakVisualState.redFire
                ? BMColors.flameOrange
                : st == StreakVisualState.blueFrozen
                ? BMColors.electricBlue
                : bmBorderColor,
          ),
        ),
        child: Row(
          children: [
            Text(c.workoutStreakEmoji, style: const TextStyle(fontSize: 34)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'استریک ورزش: ${c.workoutStreakCount} روز پیوسته',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: bmTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    c.workoutStreakStatusMessage,
                    style: TextStyle(
                      fontSize: 12.2,
                      color: bmTextSubColor,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (!canAccessGym || (bmAiCustomWorkouts.isEmpty && bmAiWeeklyWorkouts.isEmpty)) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 95),
        children: [
          buildWorkoutStreakCard(),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: bmCardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: BMColors.neonCyan.withOpacity(0.45)),
            ),
            child: Column(
              children: [
                Text(
                  !canAccessGym ? '🔒🏋️‍♂️' : '🏋️‍♂️🤖',
                  style: const TextStyle(fontSize: 42),
                ),
                const SizedBox(height: 12),
                Text(
                  !canAccessGym
                      ? 'باشگاه زنده قفله رفیق!'
                      : 'هنوز برنامه ورزشی اختصاصیت رو دریافت نکردی!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15.5,
                    color: bmTextColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  !canAccessGym
                      ? 'برای دریافت برنامه ورزشی اختصاصی و باز شدن باشگاه زنده، اول از تب پروفایل وارد حسابت شو و اشتراکت رو فعال کن! 💪🔥'
                      : 'روی دکمه زیر بزن تا مربی هوشمند بر اساس تجهیزات و هدف تو، برنامه ورزشی اختصاصی این هفته‌ت رو بسازه (سهمیه: هفته‌ای ۱ بار).',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: bmTextSubColor,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BMColors.neonCyan,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: (!canAccessGym ||
                            noWorkoutInForm ||
                            gymQuotaExhausted ||
                            bmIsGeneratingWorkout)
                        ? null
                        : () => bmGenerateAiWorkoutPlan(
                              context,
                              authHeaders: c._authHeaders,
                              onDone: () {
                                if (mounted) setState(() {});
                              },
                            ),
                    icon: bmIsGeneratingWorkout
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : const Icon(Icons.fitness_center_rounded, size: 19),
                    label: Text(
                      !canAccessGym
                          ? 'ابتدا وارد شو و اشتراک رو فعال کن 🔒'
                          : (noWorkoutInForm
                              ? 'ورزش نداری رفیق 😅'
                              : (gymQuotaExhausted
                                  ? 'سهمیه‌ت تموم شده رفیق 😉'
                                  : (bmIsGeneratingWorkout
                                      ? 'در حال ساخت برنامه ورزشی... ⏳'
                                      : 'دریافت/تمدید برنامه ورزشی'))),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 95),
      children: [
        buildWorkoutStreakCard(),
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (bmAiWeeklyWorkouts.isNotEmpty) ...[
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: bmWorkoutWeekDays.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, idx) {
                final dName = bmWorkoutWeekDays[idx];
                final dObj = bmAiWeeklyWorkouts[dName];
                final isRest = dObj == null || dObj['is_rest'] == true;
                final isSel = idx == bmSelectedWorkoutDayIdx;
                return ChoiceChip(
                  selected: isSel,
                  selectedColor: isRest ? Colors.grey.shade700 : BMColors.neonCyan,
                  backgroundColor: isRest ? Colors.grey.withOpacity(0.16) : null,
                  label: Text(
                    isRest ? '$dName (استراحت) 😴' : '$dName 💪',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 11.5,
                      color: isSel ? (isRest ? Colors.white : Colors.black) : (isRest ? bmTextMutedColor : bmTextColor),
                    ),
                  ),
                  onSelected: (_) {
                    setState(() {
                      bmSelectedWorkoutDayIdx = idx;
                      _activeStepIndex = 0;
                      _currentSet = 1;
                      _previewPhase = null;
                      if (!isRest && dObj['exercises'] is List) {
                        bmAiCustomWorkouts = (dObj['exercises'] as List)
                            .whereType()
                            .map((e) => Map<String, String>.from(e.map((k, v) => MapEntry(k.toString(), v.toString()))))
                            .toList();
                      }
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Builder(builder: (_) {
            final dName = bmWorkoutWeekDays[bmSelectedWorkoutDayIdx.clamp(0, 6)];
            final dObj = bmAiWeeklyWorkouts[dName];
            final isRest = dObj == null || dObj['is_rest'] == true;
            final focusTxt = (dObj?['focus'] ?? (isRest ? 'استراحت و ریکاوری عضلات 😴🌿' : 'تمرین اختصاصی روز $dName 💪')).toString();
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isRest ? BMColors.electricBlue.withOpacity(0.14) : BMColors.neonCyan.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isRest ? BMColors.electricBlue : BMColors.neonCyan),
              ),
              child: Row(
                children: [
                  Text(isRest ? '😴🌿' : '🎯💪', style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isRest ? '$dName: روز استراحت و ریکاوری' : 'تمرکز تمرین $dName:',
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: isRest ? BMColors.electricBlue : BMColors.neonCyan),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isRest
                              ? '$focusTxt — عضلات دیروزت امروز دارن رشد می‌کنن! آب کافی بخور و کشش سبک انجام بده 💧'
                              : focusTxt,
                          style: TextStyle(fontSize: 12, color: bmTextColor, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
        if (!(bmAiWeeklyWorkouts.isNotEmpty && (bmAiWeeklyWorkouts[bmWorkoutWeekDays[bmSelectedWorkoutDayIdx.clamp(0, 6)]]?['is_rest'] ?? true) == true)) Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: bmCardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF00E5A3).withOpacity(0.4))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Row(children: [const Icon(Icons.local_fire_department_rounded, color: Colors.orangeAccent, size: 20), const SizedBox(width: 6), Text('کالری مصرفی این تمرین: ${bmGetVisibleWorkoutCalories()} کالری 🔥', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: bmTextColor))]),InkWell(onTap: (bmGlobalDaysPerWeek <= 0 || bmIsWorkoutQuotaExhausted()) ? null : () => bmGenerateAiWorkoutPlan(context, authHeaders: c._authHeaders, onDone: () => setState(() {})), borderRadius: BorderRadius.circular(8), child: Opacity(opacity: (bmGlobalDaysPerWeek <= 0 || bmIsWorkoutQuotaExhausted()) ? 0.45 : 1.0, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: (bmGlobalDaysPerWeek <= 0 || bmIsWorkoutQuotaExhausted()) ? Colors.grey : const Color(0xFF00E5A3), borderRadius: BorderRadius.circular(8), border: Border.all(color: (bmGlobalDaysPerWeek <= 0 || bmIsWorkoutQuotaExhausted()) ? Colors.grey : const Color(0xFF00E5A3))), child: ValueListenableBuilder<int>(valueListenable: bmAiCooldownSec, builder: (_, sec, __) => Text(bmGlobalDaysPerWeek <= 0 ? 'ورزش نداری رفیق 😅' : (bmIsWorkoutQuotaExhausted() ? 'سهمیه‌ت تموم شده رفیق 😉' : (bmIsGeneratingWorkout ? 'در حال محاسبه AI... ⏳' : (sec > 0 ? '⏳ صبر کن ($sec)' : 'دریافت/تمدید برنامه ورزشی'))), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.black)))))),]),const SizedBox(height: 8),Text(bmGetSurplusRecommendation(), style: TextStyle(fontSize: 11.5, color: bmTextSubColor, height: 1.45)),])), if (!(bmAiWeeklyWorkouts.isNotEmpty && (bmAiWeeklyWorkouts[bmWorkoutWeekDays[bmSelectedWorkoutDayIdx.clamp(0, 6)]]?['is_rest'] ?? true) == true)) Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _previewPhase = (_previewPhase == 'warmup') ? null : 'warmup'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
                      decoration: BoxDecoration(
                        color: (_previewPhase == 'warmup' || (_previewPhase == null && activeStep.phase == 'warmup'))
                            ? BMColors.flameOrange.withOpacity(0.22)
                            : bmSurfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (_previewPhase == 'warmup' || (_previewPhase == null && activeStep.phase == 'warmup'))
                              ? BMColors.flameOrange
                              : bmBorderColor,
                          width: _previewPhase == 'warmup' ? 1.8 : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '۱. گرم کردن 🔥',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: (_previewPhase == 'warmup' || (_previewPhase == null && activeStep.phase == 'warmup'))
                              ? BMColors.flameOrange
                              : bmTextSubColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _previewPhase = (_previewPhase == 'main') ? null : 'main'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
                      decoration: BoxDecoration(
                        color: (_previewPhase == 'main' || (_previewPhase == null && activeStep.phase == 'main'))
                            ? BMColors.neonCyan.withOpacity(0.22)
                            : bmSurfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (_previewPhase == 'main' || (_previewPhase == null && activeStep.phase == 'main'))
                              ? BMColors.neonCyan
                              : bmBorderColor,
                          width: _previewPhase == 'main' ? 1.8 : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '۲. ست‌های اصلی 💪',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: (_previewPhase == 'main' || (_previewPhase == null && activeStep.phase == 'main'))
                              ? BMColors.neonCyan
                              : bmTextSubColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _previewPhase = (_previewPhase == 'cooldown') ? null : 'cooldown'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
                      decoration: BoxDecoration(
                        color: (_previewPhase == 'cooldown' || (_previewPhase == null && activeStep.phase == 'cooldown'))
                            ? BMColors.electricBlue.withOpacity(0.22)
                            : bmSurfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (_previewPhase == 'cooldown' || (_previewPhase == null && activeStep.phase == 'cooldown'))
                              ? BMColors.electricBlue
                              : bmBorderColor,
                          width: _previewPhase == 'cooldown' ? 1.8 : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '۳. سرد کردن ❄️',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: (_previewPhase == 'cooldown' || (_previewPhase == null && activeStep.phase == 'cooldown'))
                              ? BMColors.electricBlue
                              : bmTextSubColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_previewPhase != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: bmCardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: BMColors.neonCyan.withOpacity(0.55)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _previewPhase == 'warmup'
                              ? '📋 لیست تمرین‌های گرم کردن 🔥'
                              : (_previewPhase == 'main'
                                  ? '📋 لیست ست‌های اصلی امروز 💪'
                                  : '📋 لیست تمرین‌های سرد کردن ❄️'),
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: BMColors.neonCyan),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => setState(() => _previewPhase = null),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: BMColors.neonGreen.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: BMColors.neonGreen),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.refresh_rounded, size: 15, color: BMColors.neonGreen),
                                const SizedBox(width: 4),
                                Text(
                                  'تمرین فعلی',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: BMColors.neonGreen),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(steps.length, (i) {
                      if (steps[i].phase != _previewPhase) return const SizedBox.shrink();
                      final isNow = i == safeIdx;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: isNow ? BMColors.neonGreen.withOpacity(0.14) : bmSurfaceColor,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: isNow ? BMColors.neonGreen : bmBorderColor),
                        ),
                        child: Row(
                          children: [
                            Text(
                              isNow ? '▶️ ' : '${i + 1}. ',
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5, color: isNow ? BMColors.neonGreen : bmTextColor),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bmExStr(i, 'title', steps[i].name),
                                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: bmTextColor),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${steps[i].sets} ست • ${steps[i].repsOrDuration} • ${bmExStr(i, 'muscle', steps[i].muscleGroup)}',
                                    style: TextStyle(fontSize: 11, color: bmTextSubColor),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ],
        )]),
        const SizedBox(height: 12),
        if (!(bmAiWeeklyWorkouts.isNotEmpty && (bmAiWeeklyWorkouts[bmWorkoutWeekDays[bmSelectedWorkoutDayIdx.clamp(0, 6)]]?['is_rest'] ?? true) == true)) Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [phaseColor.withOpacity(0.18), bmCardColor],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: phaseColor, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      activeStep.phaseTitle,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: phaseColor,
                      ),
                    ),
                  ),
                  Text(
                    'حرکت ${safeIdx + 1} از ${steps.length}',
                    style: TextStyle(fontSize: 11.5, color: bmTextSubColor),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                bmExStr(safeIdx, 'title', activeStep.name),
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  color: bmTextColor,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '🎯 عضله هدف: ${bmExStr(safeIdx, 'muscle', activeStep.muscleGroup)} • تکرار: ${activeStep.repsOrDuration}',
                style: TextStyle(fontSize: 12.5, color: bmTextSubColor),
              ),
              const SizedBox(height: 12),
              BmExerciseDemoBox(
                exerciseName: bmExStr(safeIdx, 'title', activeStep.name),
                muscleGroup: bmExStr(safeIdx, 'muscle', activeStep.muscleGroup),
                allTodayNames: List.generate(steps.length, (i) => bmExStr(i, 'title', steps[i].name)),
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(activeStep.sets, (idx) {
                  final setNum = idx + 1;
                  final done = setNum < _currentSet;
                  final isCurrent = setNum == _currentSet;
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: done
                            ? BMColors.neonGreen.withOpacity(0.25)
                            : isCurrent
                            ? phaseColor.withOpacity(0.28)
                            : bmBorderColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: done
                              ? BMColors.neonGreen
                              : isCurrent
                              ? phaseColor
                              : bmBorderColor,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        done ? 'ست $setNum ✅' : 'ست $setNum',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 11.5,
                          color: done
                              ? BMColors.neonGreen
                              : isCurrent
                              ? bmTextColor
                              : bmTextMutedColor,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: bmIsDarkTheme ? Colors.black.withOpacity(0.35) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🫁 ریتم تنفس: ${bmExStr(safeIdx, 'breath', activeStep.breathingGuide)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: BMColors.neonCyan,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '💡 نکته مربی: ${bmExStr(safeIdx, 'tip', activeStep.coachNote)}',
                      style: TextStyle(
                        fontSize: 11.8,
                        color: bmTextSubColor,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (_restCoachWarning != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: BMColors.dangerRed.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: BMColors.dangerRed),
                  ),
                  child: Text(
                    _restCoachWarning!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: bmIsDarkTheme ? const Color(0xFFFFB4AB) : const Color(0xFFB91C1C),
                      height: 1.45,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (_isResting)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bmBgColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _restElapsedSeconds < 20
                          ? BMColors.warningAmber
                          : _restElapsedSeconds <= 120
                          ? BMColors.neonGreen
                          : BMColors.electricBlue,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '⏱️ زمان استراحت: $_restElapsedSeconds ثانیه (هدف: ${activeStep.targetRestSeconds} ثانیه)',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          color: bmTextColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: BMColors.neonGreen,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () => _finishRestAndProceed(activeStep),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text(
                            'پایان استراحت و شروع ست بعدی 💪🔥',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: phaseColor,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _startRestTimer,
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text(
                      'ست $_currentSet رو زدم! (شروع تایمر استراحت ⏱️)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhaseBadge({
    required String title,
    required bool active,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: active ? color.withOpacity(0.22) : bmBorderColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? color : bmBorderColor),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 11,
            color: active ? color : bmTextSubColor,
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 14. TAB 4: AI COACH CHAT (WITH LONG-PRESS TOKEN PREVIEW) & BODY PROGRESS LOG
// ============================================================================

class BodyAndAiCoachTab extends StatefulWidget {
  final BodyModController controller;
  final ValueChanged<int> onNavigateTab;

  const BodyAndAiCoachTab({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  @override
  State<BodyAndAiCoachTab> createState() => _BodyAndAiCoachTabState();
}

class _BodyAndAiCoachTabState extends State<BodyAndAiCoachTab> {
  final TextEditingController _chatInputCtrl = TextEditingController();
  final TextEditingController _weightInputCtrl = TextEditingController();
  final TextEditingController _heightInputCtrl = TextEditingController();
  final TextEditingController _bodyNoteCtrl = TextEditingController();
  String? _lastBodyAiAnalysis;

  @override
  void initState() {
    super.initState();
    _weightInputCtrl.text = (('75' == (widget.controller.profile.weightKg.toString()).toString().trim() || '75.0' == (widget.controller.profile.weightKg.toString()).toString().trim() || '60' == (widget.controller.profile.weightKg.toString()).toString().trim() || '60.0' == (widget.controller.profile.weightKg.toString()).toString().trim() || '0' == (widget.controller.profile.weightKg.toString()).toString().trim()) ? '' : (widget.controller.profile.weightKg.toString()).toString());
  }

  @override
  void dispose() {
    _chatInputCtrl.dispose();
    _weightInputCtrl.dispose();
    _heightInputCtrl.dispose();
    _bodyNoteCtrl.dispose();
    super.dispose();
  }

  void _showBodyCoinLongPressPreview(BuildContext context) {
    final c = widget.controller;
    final draft = _chatInputCtrl.text.trim().isEmpty
        ? 'پیام نمونه به مربی هوشمند'
        : _chatInputCtrl.text.trim();
    final est = AppConfig.estimateTokenAndCoinCost(
      draft,
      memoryText: c.profile.aiCoachMemory,
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: BMColors.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: BMColors.whaleGold, width: 1.5),
        ),
        title: const Row(
          children: [
            Text('🪙⚡ ', style: TextStyle(fontSize: 20)),
            Expanded(
              child: Text(
                'پیش‌نمایش مصرف توکن و بادی‌کوین',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• توکن ورودی: ${est['inputTokens']} توکن'),
            Text('• توکن خروجی تخمینی: ${est['outputTokens']} توکن'),
            Text('• مجموع کل: ${est['tokens']} توکن'),
            const Divider(height: 18),
            Text(
              '🪙 معادل بادی‌کوین: ${est['coins']} کوین',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: BMColors.whaleGold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('بستن'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) { 
    final c = widget.controller;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 95),
      children: [
        SmartAiLockBanner(
          controller: c,
          onNavigateTab: widget.onNavigateTab,
        ),

        // انتخاب مدل هوش مصنوعی (3.1 Flash Lite یا 3.1 Flash Lite)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      '🤖 گفتگو با مربی هوشمند بادی‌مود',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                    ),
                  ),
                  IconButton(
                    tooltip: 'تمام صفحه',
                    icon: Icon(Icons.fullscreen_rounded, color: BMColors.neonCyan, size: 24),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => _BmFullScreenChatPage(
                            controller: c,
                            inputCtrl: _chatInputCtrl,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  const SizedBox.shrink(),
                  const SizedBox.shrink(),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                constraints: const BoxConstraints(maxHeight: 205),
                child: ListView.builder(
                  reverse: true,
                  shrinkWrap: true,
                  itemCount: c.chatMessages.length + (c.isLoadingAi ? 1 : 0),
                  itemBuilder: (context, idx) {
                    if (c.isLoadingAi && idx == 0) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 9),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: c.isDarkMode ? bmCardColor : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: BMColors.neonCyan.withOpacity(0.5)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: BMColors.neonCyan,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'مربی هوشمند در حال نوشتن... 🤖✨',
                                style: TextStyle(fontSize: 12.5, color: bmTextSubColor),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final realIdx = c.isLoadingAi ? idx - 1 : idx;
                    final msg = c.chatMessages[c.chatMessages.length - 1 - realIdx];
                    return Align(
                      alignment: msg.isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 9),
                        padding: const EdgeInsets.all(12),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78,
                        ),
                        decoration: BoxDecoration(
                          color: msg.isUser
                              ? ((bmIsDarkTheme = c.isDarkMode) ? BMColors.neonCyan.withOpacity(0.18)
                                    : const Color(0xFFCCFBF1))
                              : ((bmIsDarkTheme = c.isDarkMode) ? bmCardColor
                                    : const Color(0xFFF1F5F9)),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: msg.isUser
                                ? BMColors.neonCyan.withOpacity(0.6)
                                : ((bmIsDarkTheme = c.isDarkMode) ? bmBorderColor
                                      : const Color(0xFFCBD5E1)),
                          ),
                        ),
                        child: Text(
                          msg.text,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.55,
                            color: bmTextColor,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _chatInputCtrl,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'سوال از مربی هوشمند...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    /* onLongPress: () => _showBodyCoinLongPressPreview(context), */
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BMColors.neonCyan,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 13,
                        ),
                      ),
                      onPressed: (c.isLoadingAi || (!c.profile.isAdmin && c.remainingLiteChatQuota <= 0))
                          ? null
                          : () {
                              final txt = _chatInputCtrl.text.trim();
                              if (txt.isEmpty) return;
                              _chatInputCtrl.clear();
                              c.sendChatMessageToCoach(context, txt);
                            },
                      child: Text(
                        (!c.profile.isAdmin && c.remainingLiteChatQuota <= 0)
                            ? 'سهمیه‌ت تموم شده رفیق 😉'
                            : '🚀 ارسال',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ثبت پیشرفت وزن و BMI
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📊 شاخص توده بدنی فعلی (BMI): ${c.profile.bmi.toStringAsFixed(1)}',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14.5,
                  color: BMColors.neonCyan,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _weightInputCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'وزن جدید (کیلوگرم)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _heightInputCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'قد جدید (اختیاری: ${c.profile.heightCm.round()})',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _bodyNoteCtrl,
                decoration: const InputDecoration(
                  labelText: 'یادداشت پیشرفت (اختیاری)',
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BMColors.neonGreen,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: (c.isLoadingAi || (!c.profile.isAdmin && c.remainingCoachAnalysisQuota <= 0))
                      ? null
                      : () async {
                          final w = double.tryParse(_weightInputCtrl.text) ?? c.profile.weightKg;
                          final h = double.tryParse(_heightInputCtrl.text);
                          final note = _bodyNoteCtrl.text.trim();
                          _bodyNoteCtrl.clear();
                          final analysis = await c.requestWeeklyBodyAnalysis(
                            context,
                            weightKg: w,
                            heightCm: h,
                            note: note,
                          );
                          if (analysis != null && mounted) {
                            setState(() => _lastBodyAiAnalysis = analysis);
                          }
                        },
                  icon: const Icon(Icons.add_chart_rounded),
                  label: Text(
                    (!c.profile.isAdmin && c.remainingCoachAnalysisQuota <= 0)
                        ? 'سهمیه‌ت تموم شده رفیق 😉'
                        : 'ثبت تغییرات قد و وزن + تحلیل AI (هفته‌ای ۱ بار) 📈',
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                  ),
                ),
              ),
              if (_lastBodyAiAnalysis != null && _lastBodyAiAnalysis!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: BMColors.neonCyan.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BMColors.neonCyan.withOpacity(0.5)),
                  ),
                  child: Text(
                    '🤖 تحلیل هفتگی مربی:\n$_lastBodyAiAnalysis',
                    style: TextStyle(fontSize: 12.5, height: 1.55, color: bmTextColor),
                  ),
                ),
              ],
              if (c.bodyLogsHistory.isNotEmpty) ...[
                const SizedBox(height: 12),
                ...c.bodyLogsHistory.reversed.map(
                  (rec) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Text('📏', style: TextStyle(fontSize: 20)),
                    title: Text(
                      '${rec.dateLabel} — وزن: ${rec.weightKg} kg (BMI: ${rec.bmi})',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      rec.note,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 15. TAB 5: PROFILE, SUBSCRIPTION (189K), DONATIONS & SECRET CEO ADMIN PANEL
// ============================================================================

class ProfileAndBillingTab extends StatefulWidget {
  final BodyModController controller;
  final ValueChanged<int> onNavigateTab;

  const ProfileAndBillingTab({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  @override
  State<ProfileAndBillingTab> createState() => _ProfileAndBillingTabState();
}

class _ProfileAndBillingTabState extends State<ProfileAndBillingTab> {
  final TextEditingController _discountInputCtrl = TextEditingController();
  final TextEditingController _ceoNewCodeCtrl = TextEditingController();
  final TextEditingController _ceoNewPercentCtrl = TextEditingController(
    text: '30',
  );

  @override
  void dispose() {
    _discountInputCtrl.dispose();
    _ceoNewCodeCtrl.dispose();
    _ceoNewPercentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) { 
    final c = widget.controller;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 95),
      children: [
        // ۱. کارت وضعیت حساب کاربری (ورود ۲ مرحله‌ای با گوگل یا شماره موبایل)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: BMColors.neonCyan.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: BMColors.neonCyan.withOpacity(0.18),
                    child: Text(
                      c.profile.isLoggedIn ? '✅' : '🔐',
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.profile.isLoggedIn
                              ? 'حساب فعال: ${c.profile.userKey}'
                              : 'هنوز وارد حسابت نشدی رفیق!',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          c.profile.isLoggedIn
                              ? 'اطلاعاتت با سرور کلودفلر سینک و امنه ☁️✨'
                              : 'با جیمیل یا شماره موبایل وارد شو تا اطلاعاتت هیچ‌وقت نپره!',
                          style: const TextStyle(
                            fontSize: 11.8,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: c.profile.isLoggedIn
                    ? OutlinedButton.icon(
                        onPressed: () => c.signOutAccount(),
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('خروج از حساب کاربری'),
                      )
                    : ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BMColors.neonCyan,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        onPressed: () => c.openTwoStepAuthModal(
                          context,
                          onNavigateHome: () => widget.onNavigateTab(0),
                        ),
                        icon: const Icon(Icons.login_rounded),
                        label: const Text(
                          'ورود یا ثبت‌نام (گوگل / شماره موبایل) 🚀',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
              ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF10B981),
              side: const BorderSide(color: Color(0xFF10B981)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => bmShowChangeContactDialog(context),
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: const Text(
              '✏️ تغییر شماره موبایل یا جیمیل',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ۲. کارت اشتراک ۱ ماهه (۴۹۹ هزار تومان) با تمدید تجمعی روز ۲۸ تا ۳۱ + کد تخفیف کانال
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [bmSurfaceColor, bmCardColor],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: BMColors.whaleGold.withOpacity(0.65)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '💎 اشتراک ۱ ماهه بادی‌مود (۴۹۹,۰۰۰ تومان در ماه)',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: BMColors.whaleGold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                c.profile.isAdmin
                    ? '👑 حساب مدیرعامل: اشتراک نامحدود VIP شما روی سرور کلودفلر فعاله!'
                    : (c.profile.hasActiveSubscription && c.profile.isFreeTrial)
                    ? '🎁 اشتراک هدیه ۳ روزه شما فعاله (${c.profile.subscriptionDaysRemaining} روز باقی‌مانده).\nاگه همین الان اشتراک ۱ ماهه بخری، این ${c.profile.subscriptionDaysRemaining} روز هم روی ماهت اضافه می‌شه! (در فاز بتا فقط اشتراک ۱ ماهه فعال است)'
                    : c.profile.hasActiveSubscription
                    ? '✅ اشتراک ۱ ماهه شما فعاله (${c.profile.subscriptionDaysRemaining} روز باقی‌مانده).\nتمدید اشتراک فقط در ۳ روز آخرِ اشتراکت (وقتی ۳ روز یا کمتر مونده باشه) باز می‌شه و روزهای باقی‌مانده به ۳۰ روز جدید اضافه می‌شه!'
                    : 'با فعال‌سازی اشتراک ۱ ماهه، قفل تمام بخش‌های هوش مصنوعی (برنامه غذایی ۷ روزه متنوع، کالری‌شمار تصویری و مربی هوشمند) باز می‌شه! 🔥',
                style: TextStyle(
                  fontSize: 12.5,
                  color: bmTextSubColor,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 12),

              // کادر کد تخفیف کانال @bodymod_channel
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _discountInputCtrl,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(
                        hintText: 'کد تخفیف کانال @bodymod_channel',
                        prefixIcon: Icon(Icons.discount_outlined, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BMColors.neonCyan,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                    ),
                    onPressed: () async {
                      final code = _discountInputCtrl.text.trim();
                      if (code.isEmpty) return;
                      final res = await c.applyChannelDiscountCode(
                        context,
                        code,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(duration: const Duration(seconds: 10), 
                            content: Text(res['message']?.toString() ?? ''),
                          ),
                        );
                      }
                    },
                    child: const Text(
                      'اعمال کد',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
              if (c.appliedDiscountPercent > 0) ...[
                const SizedBox(height: 8),
                Text(
                  '🎉 کد تخفیف ${c.appliedDiscountPercent}% اعمال شد! مبلغ قابل پرداخت: ${c.discountedSubscriptionPriceToman} تومان',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: BMColors.neonGreen,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              if (!c.profile.isAdmin)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.profile.canPurchaseOrRenewSubscription
                          ? BMColors.whaleGold
                          : bmBorderColor,
                      foregroundColor: c.profile.canPurchaseOrRenewSubscription
                          ? Colors.black
                          : bmTextSubColor,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: () =>
                        c.purchaseOrRenewMonthlySubscription(context),
                    icon: const Icon(Icons.workspace_premium_rounded),
                    label: Text(
                      !c.profile.hasActiveSubscription
                          ? 'خرید اشتراک ۱ ماهه (${c.discountedSubscriptionPriceToman} تومان) 🔥'
                          : c.profile.isFreeTrial
                          ? 'خرید اشتراک ۱ ماهه (+ حفظ ${c.profile.subscriptionDaysRemaining} روز هدیه) 🔥'
                          : c.profile.canPurchaseOrRenewSubscription
                          ? 'تمدید اشتراک ۱ ماهه (+ حفظ ${c.profile.subscriptionDaysRemaining} روز باقی‌مانده) 🔄'
                          : 'اشتراک ۳۰ روزه فعاله (${c.profile.subscriptionDaysRemaining} روز مانده — تمدید در ۳ روز آخر)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12.8,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ۳. بخش حمایت مالی چندباره و نامحدود (Consumable IAP برای خروج سریع‌تر از فاز بتا)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: BMColors.neonGreen.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('❤️🚀 ', style: TextStyle(fontSize: 20)),
                  Expanded(
                    child: Text(
                      'حمایت مالی برای خروج سریع‌تر از فاز بتا',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: BMColors.neonGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                '🤝 رفیق، این حمایت‌ها دستمون رو می‌گیره تا سریع‌تر از فاز بتا بیایم بیرون و برنامه رو بهتر و قوی‌تر کنیم.\n\n📌 فقط یه نکته‌ی صمیمی: بدون که از هر مبلغی که حمایت می‌کنی، ۱۵ تا ۳۰ درصدش به عنوان کارمزد فروشگاه کسر می‌شه و به دست ما نمی‌رسه.\n\n❤️ با این حال، همین حمایت‌های کوچیک هم برامون خیلی ارزشمنده. دمت گرم!',
                style: TextStyle(fontSize: 12.2, color: Colors.grey, height: 1.55),
              ),
              const SizedBox(height: 12),
              ...AppConfig.donationTiers.map((tier) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: BMColors.neonGreen.withOpacity(0.6),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      onPressed: () => c.purchaseRepeatableDonation(
                        context,
                        sku: tier['sku'].toString(),
                        amountToman: (tier['amount'] as num).toInt(),
                        label: tier['label'].toString(),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            tier['label'].toString(),
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13.5,
                              color: bmTextColor,
                            ),
                          ),
                          Text(
                            '${tier['desc']} (خرید چندباره ➕)',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: BMColors.neonCyan,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ۴. فرم قابل ویرایش پرونده بدنی + حافظه بلندمدت هوش مصنوعی
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '📋 ویرایش فرم مشخصات بدنی و حافظه هوش مصنوعی',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              ),
              const SizedBox(height: 12),
              EditableBodyProfileFormWidget(controller: c),
            ],
          ),
        ),

        // ۵. پنل فرماندهی کاملاً محرمانه مدیرعامل (فقط وقتی کلودفلر تایید کند اکانت متین است نمایش داده می‌شود!)
        if (c.profile.isAdmin) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bmCardColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: BMColors.whaleGold, width: 1.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '👑 پنل محرمانه مدیرعامل و ردیاب نهنگ‌ها 🐋',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          color: BMColors.whaleGold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'بروزرسانی آمار زنده از کلودفلر',
                      onPressed: () => c.fetchCeoAdminLiveStats(),
                      icon: Icon(
                        Icons.refresh_rounded,
                        color: BMColors.neonCyan,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '🔒 این بخش ۱۰۰٪ مخفی است و فقط برای جیمیل و شماره موبایل مدیرعامل در سرور کلودفلر فعال می‌شود.',
                  style: TextStyle(fontSize: 11.5, color: BMColors.neonCyan),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BMColors.whaleGold,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => _openCeoPasswordGate(context, c),
                    icon: const Icon(Icons.lock_open_rounded),
                    label: const Text(
                      '🚀 ورود به اتاق فرماندهی پیشرفته (۴ تبه + رادار ارورها)',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: bmIsDarkTheme ? [const Color(0xFF3B2F0B), bmSurfaceColor] : [const Color(0xFFFEF3C7), bmCardColor],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: BMColors.whaleGold),
                  ),
                  child: Row(
                    children: [
                      const Text('🐋', style: TextStyle(fontSize: 32)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ویژه (VIP) بالای ۱۰۰ میلیون تومن (نهنگ‌ها)',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 13.5,
                                color: BMColors.whaleGold,
                              ),
                            ),
                            Text(
                              '${c.adminTierVipWhalesCount} نفر ثبت‌شده در کلودفلر KV',
                              style: TextStyle(
                                fontSize: 12,
                                color: bmTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _ceoTile(
                        'کل کاربران',
                        '${c.adminTotalUsers} نفر',
                        BMColors.neonCyan,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ceoTile(
                        'مشترکین فعال',
                        '${c.adminActiveSubscribers} / ۱۰۰۰',
                        BMColors.neonGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _ceoTile(
                        'پایه (<۲۰ میلیون)',
                        '${c.adminTierBaseCount} نفر',
                        BMColors.warningAmber,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ceoTile(
                        'میان‌رده (۲۰ تا ۵۰)',
                        '${c.adminTierMidCount} نفر',
                        BMColors.electricBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _ceoTile(
                        'پرچمدار (۵۰ تا ۱۰۰)',
                        '${c.adminTierFlagshipCount} نفر',
                        BMColors.purpleAccent,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ceoTile(
                        'مجموع حمایت‌ها ❤️',
                        '${c.adminTotalDonationsToman} ت',
                        BMColors.flameOrange,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 22),
                Text(
                  '🎁 ساخت کد تخفیف جدید برای انتشار در @bodymod_channel:',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.8,
                    color: bmTextColor,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _ceoNewCodeCtrl,
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(
                          labelText: 'کد (مثلاً BM50)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _ceoNewPercentCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'درصد %'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BMColors.whaleGold,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 13,
                        ),
                      ),
                      onPressed: () async {
                        final msg = await c.createCeoDiscountCode(
                          code: _ceoNewCodeCtrl.text,
                          percent: int.tryParse(_ceoNewPercentCtrl.text) ?? 20,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(duration: const Duration(seconds: 10), content: Text(msg)));
                        }
                      },
                      child: const Text(
                        'ثبت کد',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (c.profile.isLoggedIn) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444).withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.55)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 22),
                    SizedBox(width: 8),
                    Text(
                      '⚠️ منطقه خطر',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'حذف کامل حساب کاربری باعث پاک شدن تمام اطلاعات، برنامه‌ها و سوابق شما از سرور می‌شود (با مهلت ۳۰ روزه برای پشیمانی).',
                  style: TextStyle(fontSize: 12, color: bmTextSubColor, height: 1.5),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      side: const BorderSide(color: Color(0xFFEF4444)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => _bmShowDeleteAccountDialog(context, c),
                    icon: const Icon(Icons.delete_forever_rounded, size: 20),
                    label: const Text(
                      'حذف کامل حساب کاربری',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }

  Widget _ceoTile(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: bmTextSubColor),
          ),
          const SizedBox(height: 4),
          Text(
            val,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}


Future<void> _bmShowDeleteAccountDialog(BuildContext context, dynamic c) async {
  final confirmCtrl = TextEditingController();
  bool isDeleting = false;
  const requiredPhrase = 'من تایید میکنم که میخام حسابمو حذف کنم';

  String norm(String s) => s
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll('\u200c', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  await showDialog(
    context: context,
    builder: (dCtx) => StatefulBuilder(
      builder: (dCtx, setSt) {
        final isMatch = norm(confirmCtrl.text) == norm(requiredPhrase);
        return AlertDialog(
          backgroundColor: Theme.of(dCtx).cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.delete_forever_rounded, color: Color(0xFFEF4444)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'حذف کامل حساب کاربری ⚠️',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFFEF4444)),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.4)),
                  ),
                  child: const Text(
                    'رفیق اگه حسابتو حذف کنی تمام اطلاعاتت از سرور پاک میشه و هیچ راه برگشتی نداره اما اگه تا یک ماه دوباره وارد بشی حذف حساب لغو میشه.\nدرضمن اگه پرداختی هم انجام دادی اونم حذف میشه!',
                    style: TextStyle(fontSize: 12.5, height: 1.6, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'برای تایید، دقیقاً عبارت زیر رو تایپ کن:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const SelectableText(
                  requiredPhrase,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: Color(0xFFEF4444)),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: confirmCtrl,
                  onChanged: (_) => setSt(() {}),
                  decoration: InputDecoration(
                    hintText: requiredPhrase,
                    hintStyle: const TextStyle(fontSize: 11.5),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isDeleting ? null : () => Navigator.pop(dCtx),
              child: const Text('پشیمون شدم'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
              ),
              onPressed: (!isMatch || isDeleting)
                  ? null
                  : () async {
                      setSt(() => isDeleting = true);
                      try {
                        final uid = (c.profile.email.toString().isNotEmpty
                                ? c.profile.email
                                : c.profile.phone)
                            .toString()
                            .trim();
                        await http.post(
                          Uri.parse('https://bodymod-api.workers.dev/api/account/delete-request'),
                          headers: {
                            'Content-Type': 'application/json',
                            if (uid.isNotEmpty) 'X-User-ID': uid,
                          },
                          body: jsonEncode({'confirm': true}),
                        );
                        if (dCtx.mounted) Navigator.pop(dCtx);
                        await c.signOutAccount();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              duration: Duration(seconds: 10),
                              backgroundColor: Color(0xFFEF4444),
                              content: Text('حسابت برای حذف در ۳۰ روز آینده زمان‌بندی شد. اگه تا ۱ ماه دوباره وارد بشی، حذفش لغو میشه! ⏳'),
                            ),
                          );
                        }
                      } catch (_) {
                        setSt(() => isDeleting = false);
                      }
                    },
              child: Text(isDeleting ? 'در حال ثبت...' : 'تایید و حذف حساب'),
            ),
          ],
        );
      },
    ),
  );
}

// ============================================================================
// 👑 اتاق فرماندهی محرمانه مدیرعامل بادی‌مود (قفل دو‌لایه سرور + ۴ تب گرافیکی)
// ============================================================================
Future<void> _openCeoPasswordGate(
  BuildContext context,
  BodyModController c,
) async {
  if (!c.profile.isAdmin) return;
  final passCtrl = TextEditingController();
  String errText = '';
  bool loading = false;

  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => AlertDialog(
        backgroundColor: bmCardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: BMColors.whaleGold, width: 1.5),
        ),
        title: Row(
          children: [
            Icon(Icons.shield_rounded, color: BMColors.whaleGold),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'قفل امنیتی پنل مدیرعامل 🔐',
                style: TextStyle(
                  color: bmTextColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'رمز محرمانه سمت سرور کلودفلر را وارد کن تا آمار زنده و رادار ارورها باز شود:',
              style: TextStyle(color: bmTextSubColor, fontSize: 12.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passCtrl,
              obscureText: true,
              autofocus: true,
              style: TextStyle(color: bmTextColor),
              decoration: InputDecoration(
                labelText: 'رمز عبور محرمانه',
                prefixIcon: Icon(Icons.key_rounded, color: BMColors.whaleGold),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            if (errText.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                errText,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('انصراف'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: BMColors.whaleGold,
              foregroundColor: Colors.black,
            ),
            onPressed: loading
                ? null
                : () async {
                    final p = passCtrl.text.trim();
                    if (p.isEmpty) {
                      setSt(() => errText = 'رمز رو وارد کن قهرمان! 🔑');
                      return;
                    }
                    setSt(() {
                      loading = true;
                      errText = '';
                    });
                    final res = await c.fetchCeoAdminLiveStats(password: p);
                    if (!ctx.mounted) return;
                    if (res['ok'] == true) {
                      Navigator.pop(ctx);
                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CeoCommandCenterPage(controller: c),
                          ),
                        );
                      }
                    } else {
                      setSt(() {
                        loading = false;
                        errText = (res['error'] ?? 'رمز اشتباهه! ❌').toString();
                      });
                    }
                  },
            icon: loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                  )
                : const Icon(Icons.lock_open_rounded),
            label: Text(loading ? 'در حال بررسی...' : 'باز کردن پنل'),
          ),
        ],
      ),
    ),
  );
}

class CeoCommandCenterPage extends StatefulWidget {
  final BodyModController controller;
  const CeoCommandCenterPage({super.key, required this.controller});

  @override
  State<CeoCommandCenterPage> createState() => _CeoCommandCenterPageState();
}

class _CeoCommandCenterPageState extends State<CeoCommandCenterPage> {
  bool _refreshing = false;
  String _filterGender = 'all'; // all | male | female
  String _filterCity = 'همه شهرها';
  String _filterSub = 'all'; // all | paid | trial

  Future<void> _reload() async {
    setState(() => _refreshing = true);
    await widget.controller.fetchCeoAdminLiveStats();
    if (mounted) setState(() => _refreshing = false);
  }

  Widget _statBox(String title, String mainVal, String subVal, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bmCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: bmTextMutedColor, fontSize: 11.5)),
          const SizedBox(height: 6),
          Text(
            mainVal,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (subVal.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(subVal, style: TextStyle(color: bmTextSubColor, fontSize: 11)),
          ],
        ],
      ),
    );
  }

  Widget _barRow(String label, int count, double percent, Color color) {
    final double ratio = (percent / 100.0).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: bmTextColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                '${percent.toStringAsFixed(1)}٪  ($count نفر)',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w900,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 9,
              backgroundColor: bmSurfaceColor,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = widget.controller.adminFullStats;
    final int totalUsers = (stats['total_registered_users'] as num?)?.toInt() ?? 0;
    final int paidCount = (stats['paid_subscribers_count'] as num?)?.toInt() ?? 0;
    final double paidPct = (stats['paid_subscribers_percent'] as num?)?.toDouble() ?? 0.0;
    final int trialCount = (stats['active_trial_users_count'] as num?)?.toInt() ?? 0;
    final double trialPct = (stats['active_trial_users_percent'] as num?)?.toDouble() ?? 0.0;
    final int todayAi = (stats['today_ai_requests'] as num?)?.toInt() ?? 0;
    final int onlineNow = (stats['online_users_now'] as num?)?.toInt() ?? 0;
    final tokMap = (stats['token_usage'] as Map?) ?? {};
    final int tokDaily = (tokMap['daily'] as num?)?.toInt() ?? 0;
    final int tokWeekly = (tokMap['weekly'] as num?)?.toInt() ?? 0;
    final int tokMonthly = (tokMap['monthly'] as num?)?.toInt() ?? 0;
    final int tokYearly = (tokMap['yearly'] as num?)?.toInt() ?? 0;
    final int tokAllTime = (tokMap['all_time'] as num?)?.toInt() ?? 0;
    final ceoTokMap = (stats['ceo_token_usage'] as Map?) ?? {};
    final int ceoTokDaily = (ceoTokMap['daily'] as num?)?.toInt() ?? 0;
    final int ceoTokWeekly = (ceoTokMap['weekly'] as num?)?.toInt() ?? 0;
    final int ceoTokMonthly = (ceoTokMap['monthly'] as num?)?.toInt() ?? 0;
    final int ceoTokYearly = (ceoTokMap['yearly'] as num?)?.toInt() ?? 0;
    final int ceoTokAllTime = (ceoTokMap['all_time'] as num?)?.toInt() ?? 0;
    final bool ceoKeyOk = stats['ceo_dedicated_key_active'] == true;

    final topH = (stats['top_highlights'] as Map?) ?? {};
    final topG = (topH['top_gender'] as Map?) ?? {};
    final topC = (topH['top_city'] as Map?) ?? {};
    final topA = (topH['top_age'] as Map?) ?? {};

    final gStats = (stats['gender_stats'] as Map?) ?? {};
    final maleMap = (gStats['male'] as Map?) ?? {};
    final femaleMap = (gStats['female'] as Map?) ?? {};

    final List ageGroups = (stats['age_groups'] as List?) ?? [];
    final List cityRankings = (stats['city_rankings'] as List?) ?? [];
    final List ageRankings = (stats['age_rankings'] as List?) ?? [];
    final List errorRadar = (stats['error_radar'] as List?) ?? [];
    final List allUsers = (stats['users_directory'] as List?) ?? [];

    // لیست شهرهای موجود برای فیلتر ترکیبی
    final List<String> cityDropdownItems = ['همه شهرها'];
    for (final cItem in cityRankings) {
      if (cItem is Map && cItem['city'] != null) {
        final cname = cItem['city'].toString();
        if (!cityDropdownItems.contains(cname)) cityDropdownItems.add(cname);
      }
    }
    if (!cityDropdownItems.contains(_filterCity)) {
      _filterCity = 'همه شهرها';
    }

    // اعمال فیلتر ترکیبی
    final filteredUsers = allUsers.where((u) {
      if (u is! Map) return false;
      if (_filterGender != 'all' && u['gender'] != _filterGender) return false;
      if (_filterCity != 'همه شهرها' && (u['city'] ?? '') != _filterCity) return false;
      if (_filterSub == 'paid' && u['hasPaidSub'] != true) return false;
      if (_filterSub == 'trial' && u['hasFreeTrial'] != true) return false;
      return true;
    }).toList();
    final double filteredPct = totalUsers > 0
        ? (filteredUsers.length / totalUsers) * 100.0
        : 0.0;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: bmBgColor,
        appBar: AppBar(
          backgroundColor: bmCardColor,
          title: Row(
            children: [
              Icon(Icons.workspace_premium_rounded, color: BMColors.whaleGold),
              const SizedBox(width: 8),
              const Text(
                'اتاق فرماندهی مدیرعامل 👑',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'بروزرسانی زنده از کلودفلر',
              onPressed: _refreshing ? null : _reload,
              icon: _refreshing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.refresh_rounded, color: BMColors.neonCyan),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: BMColors.whaleGold,
            labelColor: BMColors.whaleGold,
            unselectedLabelColor: bmTextMutedColor,
            tabs: [
              const Tab(text: '📊 کلیات'),
              const Tab(text: '🏙️ شهر و سن'),
              const Tab(text: '🔍 فیلتر زنده'),
              Tab(text: '🚨 رادار ارور (${errorRadar.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // ================= تب ۱: کلیات =================
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: ceoKeyOk
                        ? BMColors.neonGreen.withValues(alpha: 0.14)
                        : BMColors.flameOrange.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: ceoKeyOk ? BMColors.neonGreen : BMColors.flameOrange,
                    ),
                  ),
                  child: Text(
                    ceoKeyOk
                        ? '🟢 کلید API اختصاصی مدیرعامل (CEO_GEMINI_API_KEY) فعال و جدا از مشتری‌هاست!'
                        : '🟠 کلید اختصاصی مدیرعامل هنوز روی کلودفلر ست نشده (از کلیدهای عمومی استفاده می‌شود).',
                    style: TextStyle(
                      color: bmTextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _statBox(
                        'کل کاربران ثبت‌نامی 👥',
                        '$totalUsers نفر',
                        'بدون فیلتر (دیتابیس کلودفلر)',
                        BMColors.neonCyan,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _statBox(
                        'درخواست هوش مصنوعی امروز 🤖',
                        '$todayAi بار',
                        'ترافیک زنده امروز',
                        BMColors.purpleAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _statBox(
                        'خریدار اشتراک پولی 💎',
                        '$paidCount نفر',
                        '${paidPct.toStringAsFixed(1)}٪ از کل کاربران',
                        BMColors.neonGreen,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _statBox(
                        'اشتراک رایگان ۳ روزه (الآن) 🎁',
                        '$trialCount نفر',
                        '${trialPct.toStringAsFixed(1)}٪ (کاربران جدید فعال)',
                        BMColors.whaleGold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _statBox(
                  'کاربران آنلاین الان 🟢',
                  '$onlineNow نفر',
                  'کاربران فعال در ۵ دقیقه اخیر',
                  BMColors.neonGreen,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bmCardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: BMColors.neonCyan.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🪙 آمار مصرف توکن هوش مصنوعی (کل سرور)',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5),
                      ),
                      const SizedBox(height: 8),
                      Text('• امروز: $tokDaily توکن', style: TextStyle(color: bmTextSubColor, fontSize: 12.5)),
                      Text('• این هفته: $tokWeekly توکن', style: TextStyle(color: bmTextSubColor, fontSize: 12.5)),
                      Text('• این ماه: $tokMonthly توکن', style: TextStyle(color: bmTextSubColor, fontSize: 12.5)),
                      Text('• امسال: $tokYearly توکن', style: TextStyle(color: bmTextSubColor, fontSize: 12.5)),
                      const Divider(height: 14),
                      Text(
                        '🔥 کل مصرف کاربران از شروع سرور: $tokAllTime توکن',
                        style: TextStyle(color: BMColors.neonCyan, fontWeight: FontWeight.w900, fontSize: 13),
                      ),
                      const Divider(height: 18),
                      const Text(
                        '👑 مصرف کلید اختصاصی مدیرعامل (API خودت)',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5),
                      ),
                      const SizedBox(height: 6),
                      Text('• امروز: $ceoTokDaily توکن', style: TextStyle(color: bmTextSubColor, fontSize: 12.5)),
                      Text('• این هفته: $ceoTokWeekly توکن', style: TextStyle(color: bmTextSubColor, fontSize: 12.5)),
                      Text('• این ماه: $ceoTokMonthly توکن', style: TextStyle(color: bmTextSubColor, fontSize: 12.5)),
                      Text('• امسال: $ceoTokYearly توکن', style: TextStyle(color: bmTextSubColor, fontSize: 12.5)),
                      const SizedBox(height: 4),
                      Text(
                        '💎 کل مصرف API مدیرعامل: $ceoTokAllTime توکن',
                        style: TextStyle(color: BMColors.whaleGold, fontWeight: FontWeight.w900, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: const [],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bmCardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: BMColors.whaleGold.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🏆 بیشترین آمار کاربران (Top Highlights)',
                        style: TextStyle(
                          color: BMColors.whaleGold,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '• بیشترین جنسیت: ${topG['label'] ?? '-'} — ${topG['percent'] ?? 0}٪ (${topG['count'] ?? 0} نفر)',
                        style: TextStyle(color: bmTextColor, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '• بیشترین شهر: ${topC['city'] ?? '-'} — ${topC['percent'] ?? 0}٪ (${topC['count'] ?? 0} نفر)',
                        style: TextStyle(color: bmTextColor, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '• بیشترین سن: ${topA['label'] ?? '-'} — ${topA['percent'] ?? 0}٪ (${topA['count'] ?? 0} نفر)',
                        style: TextStyle(color: bmTextColor, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bmCardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: bmBorderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '⚧ تفکیک جنسیتی (درصد و تعداد دقیق)',
                        style: TextStyle(
                          color: bmTextColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _barRow(
                        'آقایان 👨',
                        (maleMap['count'] as num?)?.toInt() ?? 0,
                        (maleMap['percent'] as num?)?.toDouble() ?? 0.0,
                        BMColors.electricBlue,
                      ),
                      _barRow(
                        'خانم‌ها 👩',
                        (femaleMap['count'] as num?)?.toInt() ?? 0,
                        (femaleMap['percent'] as num?)?.toDouble() ?? 0.0,
                        Colors.pinkAccent,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bmCardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: bmBorderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🎂 دسته‌بندی سنی کاربران',
                        style: TextStyle(
                          color: bmTextColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...ageGroups.map((ag) {
                        final m = ag as Map;
                        return _barRow(
                          (m['label'] ?? '').toString(),
                          (m['count'] as num?)?.toInt() ?? 0,
                          (m['percent'] as num?)?.toDouble() ?? 0.0,
                          BMColors.neonCyan,
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),

            // ================= تب ۲: رتبه‌بندی شهرها و سن دقیق =================
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bmCardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: BMColors.neonCyan.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🏙️ رتبه‌بندی شهرها (از بیشترین به کمترین — ${cityRankings.length} شهر)',
                        style: TextStyle(
                          color: BMColors.neonCyan,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (cityRankings.isEmpty)
                        Text('هنوز شهری ثبت نشده است.', style: TextStyle(color: bmTextMutedColor))
                      else
                        ...cityRankings.map((item) {
                          final m = item as Map;
                          return _barRow(
                            (m['city'] ?? 'نامشخص').toString(),
                            (m['count'] as num?)?.toInt() ?? 0,
                            (m['percent'] as num?)?.toDouble() ?? 0.0,
                            BMColors.neonGreen,
                          );
                        }),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bmCardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: BMColors.whaleGold.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📅 رتبه‌بندی دقیق سن به تفکیک سال (از بیشترین به کمترین)',
                        style: TextStyle(
                          color: BMColors.whaleGold,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (ageRankings.isEmpty)
                        Text('هنوز سنی ثبت نشده است.', style: TextStyle(color: bmTextMutedColor))
                      else
                        ...ageRankings.map((item) {
                          final m = item as Map;
                          return _barRow(
                            (m['label'] ?? '').toString(),
                            (m['count'] as num?)?.toInt() ?? 0,
                            (m['percent'] as num?)?.toDouble() ?? 0.0,
                            BMColors.purpleAccent,
                          );
                        }),
                    ],
                  ),
                ),
              ],
            ),

            // ================= تب ۳: فیلتر ترکیبی زنده =================
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bmCardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: bmBorderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🔍 فیلتر ترکیبی هوشمند',
                        style: TextStyle(
                          color: bmTextColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('همه جنسیت‌ها'),
                            selected: _filterGender == 'all',
                            onSelected: (_) => setState(() => _filterGender = 'all'),
                          ),
                          ChoiceChip(
                            label: const Text('آقایان 👨'),
                            selected: _filterGender == 'male',
                            onSelected: (_) => setState(() => _filterGender = 'male'),
                          ),
                          ChoiceChip(
                            label: const Text('خانم‌ها 👩'),
                            selected: _filterGender == 'female',
                            onSelected: (_) => setState(() => _filterGender = 'female'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('همه اشتراک‌ها'),
                            selected: _filterSub == 'all',
                            onSelected: (_) => setState(() => _filterSub = 'all'),
                          ),
                          ChoiceChip(
                            label: const Text('پولی 💎'),
                            selected: _filterSub == 'paid',
                            onSelected: (_) => setState(() => _filterSub = 'paid'),
                          ),
                          ChoiceChip(
                            label: const Text('رایگان ۳ روزه 🎁'),
                            selected: _filterSub == 'trial',
                            onSelected: (_) => setState(() => _filterSub = 'trial'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: _filterCity,
                        dropdownColor: bmCardColor,
                        decoration: InputDecoration(
                          labelText: 'فیلتر بر اساس شهر 🏙️',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: cityDropdownItems
                            .map((cName) => DropdownMenuItem(
                                  value: cName,
                                  child: Text(cName, style: TextStyle(color: bmTextColor)),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _filterCity = v);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _statBox(
                  'نتیجه فیلتر فعلی 🎯',
                  '${filteredUsers.length} نفر (${filteredPct.toStringAsFixed(1)}٪ از کل)',
                  'از مجموع $totalUsers کاربر ثبت‌نامی',
                  BMColors.neonGreen,
                ),
                const SizedBox(height: 12),
                ...filteredUsers.take(60).map((u) {
                  final m = u as Map;
                  return Card(
                    color: bmCardColor,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(
                        '${m['name'] ?? 'کاربر'} (${m['city'] ?? 'ثبت نشده'})',
                        style: TextStyle(color: bmTextColor, fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
                      subtitle: Text(
                        'سن: ${m['age'] ?? '-'} | ${m['gender'] == 'female' ? 'خانم' : 'آقا'} | ${m['userKey'] ?? ''}',
                        style: TextStyle(color: bmTextMutedColor, fontSize: 11.5),
                      ),
                      trailing: Text(
                        m['hasPaidSub'] == true
                            ? '💎 پولی'
                            : (m['hasFreeTrial'] == true ? '🎁 ۳روزه' : 'عادی'),
                        style: TextStyle(
                          color: m['hasPaidSub'] == true ? BMColors.neonGreen : BMColors.whaleGold,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),

            // ================= تب ۴: رادار خودکار ارورها =================
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '🚨 ارورهای ثبت‌شده قبل از گزارش کاربران (${errorRadar.length})',
                        style: TextStyle(
                          color: bmTextColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    if (errorRadar.isNotEmpty)
                      TextButton.icon(
                        onPressed: () async {
                          final ok = await widget.controller.clearCeoErrorRadar();
                          if (ok && mounted) setState(() {});
                        },
                        icon: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
                        label: const Text('پاکسازی', style: TextStyle(color: Colors.redAccent)),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (errorRadar.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: bmCardColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: BMColors.neonGreen.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.verified_rounded, color: BMColors.neonGreen, size: 42),
                        const SizedBox(height: 8),
                        Text(
                          'ایول! هیچ اروری برای هیچ کاربری ثبت نشده! 😎✅',
                          style: TextStyle(color: bmTextColor, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  )
                else
                  ...errorRadar.map((err) {
                    final m = err as Map;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: bmCardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '⚠️ ${m['message'] ?? 'خطا'} (کد ${m['status'] ?? 500})',
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'مسیر: ${m['path'] ?? '-'} | کاربر: ${m['userKey'] ?? '-'}',
                            style: TextStyle(color: bmTextSubColor, fontSize: 11.5),
                          ),
                          Text(
                            'زمان: ${m['tehranDate'] ?? ''} (${m['time'] ?? ''})',
                            style: TextStyle(color: bmTextMutedColor, fontSize: 11),
                          ),
                          if ((m['details'] ?? '').toString().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              m['details'].toString(),
                              style: TextStyle(color: bmTextMutedColor, fontSize: 11),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


// ================= RATING POPUP (AUTO-INJECTED) =================
final GlobalKey<NavigatorState> bmNavigatorKey = GlobalKey<NavigatorState>();
bool _bmRateDialogOpen = false;

Future<void> bmMaybeShowRatingPopup() async {
  if (_bmRateDialogOpen) return;
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('bm_rate_done_v1') == true) return;

    final int count = prefs.getInt('bm_rate_count_v1') ?? 0;
    final int lastMs = prefs.getInt('bm_rate_last_ms_v1') ?? 0;
    final int nowMs = DateTime.now().millisecondsSinceEpoch;

    // 1 بار اول + 4 هفته (هر 7 روز) + 5 ماه (هر 30 روز) = مجموعاً 10 بار در 6 ماه
    if (count >= 10) return;
    if (count > 0) {
      final int waitDays = (count <= 4) ? 7 : 30;
      if (nowMs - lastMs < waitDays * 86400000) return;
    }

    _bmRateDialogOpen = true;
    await Future.delayed(const Duration(seconds: 2));

    final ctx = bmNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) {
      _bmRateDialogOpen = false;
      return;
    }

    await prefs.setInt('bm_rate_count_v1', count + 1);
    await prefs.setInt('bm_rate_last_ms_v1', DateTime.now().millisecondsSinceEpoch);

    const String flavor = String.fromEnvironment('STORE_FLAVOR', defaultValue: 'bazaar');
    final bool isMyket = flavor.toLowerCase() == 'myket';
    final String storeName = isMyket ? 'مایکت' : 'بازار';
    final String storeUrl = isMyket
        ? 'https://myket.ir/app/ir.matinmohammadi.bodymod'
        : 'https://cafebazaar.ir/app/ir.matinmohammadi.bodymod';

    await showDialog(
      context: ctx,
      barrierDismissible: true,
      builder: (dCtx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text(
              'نظرت بادی‌مود رو می‌سازه! ⭐️🚀',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            content: Text(
              'بادی‌مود با کلی عشق و زحمت ساخته شده، اما تا وقتی تو نظر ندی، بادی‌مود بهتر نمی‌شه! 💪\n\n'
              'من با آغوش باز منتظر تمام پیشنهادها و انتقادهای تو هستم. فقط ۱۰ ثانیه وقت بذار و با ثبت امتیاز و یه نظر کوتاه توی $storeName، هم از ما حمایت کن و هم کمک کن بادی‌مود رو هر روز خفن‌تر کنیم! ❤️✨',
              style: const TextStyle(height: 1.6, fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dCtx).pop(),
                child: const Text('بعداً'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  await prefs.setBool('bm_rate_done_v1', true);
                  if (dCtx.mounted) Navigator.of(dCtx).pop();
                  await launchUrl(
                    Uri.parse(storeUrl),
                    mode: LaunchMode.externalApplication,
                  );
                },
                child: const Text('ثبت امتیاز و نظر ⭐️'),
              ),
            ],
          ),
        );
      },
    );
  } catch (_) {
  } finally {
    _bmRateDialogOpen = false;
  }
}
// ================================================================


// ================= FULLSCREEN CHAT & MEAL FEEDBACK =================
final Map<String, int> _bmMealVotes = {};

Future<void> _bmHandleMealVote(
  BuildContext context,
  String mealKey,
  int vote,
  void Function(int)? onNavigateTab, {
  BodyModController? controller,
}) async {
  _bmMealVotes[mealKey] = (_bmMealVotes[mealKey] == vote) ? 0 : vote;
  if (_bmMealVotes[mealKey] == 0) return;

  await showDialog(
    context: context,
    builder: (dCtx) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            vote == 1 ? 'ایول! نوش جونت 😋👍' : 'مرسی که نظرتو گفتی 🙏👎',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: const Text(
            'میتونی دلیلتو توی قسمت چت برام بگی تا هفته بعد در نظر بگیرم البته اجباری نیست 😊💬',
            style: TextStyle(height: 1.6, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dCtx).pop(),
              child: const Text('باشه'),
            ),
            if (onNavigateTab != null)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BMColors.neonCyan,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.of(dCtx).pop();
                  if (controller != null) {
                    const inviteText = 'رفیق اگه پیشنهاد یا انتقادی داری خیلی راحت و بی تعارف به من بگو\nحتی اگه انتقاد هم کنی نه تنها ناراحت نمیشم بلکه خودمو بهتر میکنم و خیلی هم خوشحال میشم 😂😍';
                    if (controller.chatMessages.isEmpty || controller.chatMessages.last.text != inviteText) {
                      final now = TimeOfDay.now();
                      final timeStr = '\${now.hour.toString().padLeft(2, "0")}:\${now.minute.toString().padLeft(2, "0")}';
                      controller.chatMessages.add(
                        ChatMessageModel(
                          id: 'ai_feedback_\${DateTime.now().millisecondsSinceEpoch}',
                          isUser: false,
                          text: inviteText,
                          timeLabel: timeStr,
                          estimatedTokens: 0,
                          estimatedCoins: 0,
                        ),
                      );
                      controller.saveAllToDisk();
                      controller.notifyListeners();
                    }
                  }
                  onNavigateTab(3);
                },
                child: const Text('رفتن به چت 🤖', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
          ],
        ),
      );
    },
  );
}

class _BmFullScreenChatPage extends StatelessWidget {
  final dynamic controller;
  final TextEditingController inputCtrl;

  const _BmFullScreenChatPage({
    required this.controller,
    required this.inputCtrl,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bmTextColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            '🤖 مربی هوشمند بادی‌مود',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          actions: [
            IconButton(
              tooltip: 'خروج از تمام صفحه',
              icon: Icon(Icons.fullscreen_exit_rounded, color: BMColors.neonCyan, size: 26),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        body: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(14),
                    itemCount: controller.chatMessages.length + (controller.isLoadingAi ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (controller.isLoadingAi && index == 0) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text('مربی در حال نوشتن... ✍️'),
                          ),
                        );
                      }
                      final realIdx = controller.isLoadingAi ? index - 1 : index;
                      final msg = controller.chatMessages[controller.chatMessages.length - 1 - realIdx];
                      final bool isUser = msg.isUser;
                      return Align(
                        alignment: isUser ? Alignment.centerLeft : Alignment.centerRight,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.84),
                          decoration: BoxDecoration(
                            color: isUser
                                ? BMColors.neonCyan.withOpacity(0.18)
                                : Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isUser ? BMColors.neonCyan : Theme.of(context).dividerColor,
                            ),
                          ),
                          child: SelectableText(
                            msg.text,
                            style: TextStyle(fontSize: 13.5, height: 1.6, color: bmTextColor),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  color: Colors.amber.withOpacity(0.12),
                  child: const Text(
                    '⚠️ رفیق فعلاً هوش مصنوعی ما کندذهن محسوب میشه 😂 فقط ۱۰ تا پیام قبلی رو یادش میمونه!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: Colors.amber, fontWeight: FontWeight.w600),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: inputCtrl,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            minLines: 1,
                            maxLines: 5,
                            decoration: const InputDecoration(
                              hintText: 'سوال یا پیام برای مربی هوشمند...',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: BMColors.neonCyan,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                          ),
                          onPressed: (controller.isLoadingAi || (!controller.profile.isAdmin && controller.remainingLiteChatQuota <= 0))
                              ? null
                              : () {
                                  final txt = inputCtrl.text.trim();
                                  if (txt.isEmpty) return;
                                  inputCtrl.clear();
                                  controller.sendChatMessageToCoach(context, txt);
                                },
                          child: Text(
                            (!controller.profile.isAdmin && controller.remainingLiteChatQuota <= 0)
                                ? 'سهمیه تموم شد 😉'
                                : '🚀 ارسال',
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

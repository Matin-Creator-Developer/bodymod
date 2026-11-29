import re

with open('lib/main.dart', 'r', encoding='utf-8') as f:
    m = f.read()

new_demo_classes = r'''class BmExerciseOfflineManager {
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
                          const SnackBar(content: Text('همه‌ی انیمیشن‌های امروز برای حالت آفلاین (تا ۳ روز) دانلود شد! ⚡📥')),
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
}'''

m_cls_pat = re.compile(r'class BmExerciseOfflineManager \{.*?(?=\nclass BmNativeBridge \{)', re.S)
assert m_cls_pat.search(m), "❌ کلاس‌های BmExercise پیدا نشد!"
m = m_cls_pat.sub(new_demo_classes + '\n', m, count=1)

# جایگزینی دقیقِ Container با شمارش پرانتزهای باز و بسته
marker = 'میتونی اسم تمرین رو توی گوگل سرچ کنی و ببینی چطوری انجام میشه'
idx = m.find(marker)
assert idx != -1, "❌ متن گوگل پیدا نشد!"
start = m.rfind('Container(', 0, idx)
assert start != -1, "❌ شروع Container پیدا نشد!"

depth = 0
end = -1
for i in range(start, len(m)):
    if m[i] == '(':
        depth += 1
    elif m[i] == ')':
        depth -= 1
        if depth == 0:
            end = i + 1
            break

assert end != -1, "❌ پایان Container پیدا نشد!"

new_box_call = """BmExerciseDemoBox(
                exerciseName: bmExStr(safeIdx, 'title', activeStep.name),
                muscleGroup: bmExStr(safeIdx, 'muscle', activeStep.muscleGroup),
                allTodayNames: List.generate(steps.length, (i) => bmExStr(i, 'title', steps[i].name)),
              )"""

m = m[:start] + new_box_call + m[end:]

with open('lib/main.dart', 'w', encoding='utf-8') as f:
    f.write(m)
print("✅ lib/main.dart با شمارش دقیق پرانتزها جراحی شد! 🎉")

import re, shutil

path = "lib/main.dart"
shutil.copy(path, path + ".bak_rate")

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

if "bmNavigatorKey" in code:
    print("⚠️ قبلاً اضافه شده!")
    exit(0)

# 1. اضافه کردن navigatorKey به MaterialApp
if "return MaterialApp(" in code:
    code = code.replace(
        "return MaterialApp(",
        "return MaterialApp(\n          navigatorKey: bmNavigatorKey,",
        1
    )
    print("✅ navigatorKey به MaterialApp وصل شد.")
else:
    print("❌ MaterialApp پیدا نشد!")
    exit(1)

# 2. کد کامل پاپ‌آپ امتیازدهی و زمان‌بندی
rating_code = r'''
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
'''

code = code + "\n" + rating_code

# 3. تزریق تریگر بعد از جواب موفق هر 5 بخش هوش مصنوعی
endpoints = [
    "/api/ai/workout-plan",
    "/api/ai/coach-analysis",
    "/api/ai/calorie",
    "/api/ai/weekly-plan",
    "/api/ai/chat",
]

lines = code.splitlines(keepends=True)
injected = 0

for ep in endpoints:
    found_ep = False
    for i, line in enumerate(lines):
        if ep in line:
            found_ep = True
            # جستجو در 35 خط بعدی برای پیدا کردن شرط موفقیت (statusCode == 200)
            for j in range(i + 1, min(i + 36, len(lines))):
                if re.search(r"statusCode\s*(==|>=)\s*200", lines[j]) and "{" in lines[j]:
                    indent = re.match(r"^(\s*)", lines[j]).group(1) + "  "
                    lines.insert(j + 1, f"{indent}bmMaybeShowRatingPopup();\n")
                    print(f"✅ تریگر برای {ep} در خط {j + 2} اضافه شد.")
                    injected += 1
                    break
            else:
                print(f"⚠️ شرط 200 برای {ep} پیدا نشد!")
            break
    if not found_ep:
        print(f"⚠️ اندپوینت {ep} پیدا نشد!")

with open(path, "w", encoding="utf-8") as f:
    f.writelines(lines)

print(f"\n🎉 تمام! مجموعاً {injected} از 5 بخش هوش مصنوعی متصل شدند.")

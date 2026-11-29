with open('lib/main.dart', 'r', encoding='utf-8') as f:
    m = f.read()

cond = "if (!(bmAiWeeklyWorkouts.isNotEmpty && (bmAiWeeklyWorkouts[bmWorkoutWeekDays[bmSelectedWorkoutDayIdx.clamp(0, 6)]]?['is_rest'] ?? true) == true)) "

pos = m.find("bmExStr(safeIdx, 'title', activeStep.name)")
assert pos != -1, "❌ کارت تمرین پیدا نشد!"

# پیدا کردن شروع دقیقِ Container کارتِ تمرین (قبل از phaseTitle)
pt_pos = m.rfind("activeStep.phaseTitle", 0, pos)
assert pt_pos != -1, "❌ phaseTitle داخل کارت پیدا نشد!"

card_start = m.rfind("Container(", 0, pt_pos)
assert card_start != -1, "❌ شروع Container کارت پیدا نشد!"

# اگه قبلاً شرط رو نذاشته باشیم، الان می‌ذاریمش
if cond not in m[card_start - 180 : card_start + 10]:
    m = m[:card_start] + cond + m[card_start:]
    with open('lib/main.dart', 'w', encoding='utf-8') as f:
        f.write(m)
    print("✅ کارتِ تمرین توی روزهای استراحت کاملاً مخفی شد! 🎉")
else:
    print("ℹ️ شرط از قبل روی کارت اعمال شده بود.")

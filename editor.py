with open('lib/main.dart', 'r', encoding='utf-8') as f:
    m = f.read()

cond = "if (!(bmAiWeeklyWorkouts.isNotEmpty && (bmAiWeeklyWorkouts[bmWorkoutWeekDays[bmSelectedWorkoutDayIdx.clamp(0, 6)]]?['is_rest'] ?? true) == true)) "

pos = m.find("کالری مصرفی این تمرین:")
assert pos != -1, "❌ باکس کالری مصرفی پیدا نشد!"

box_start = m.rfind("Container(", 0, pos)
assert box_start != -1, "❌ شروع Container باکس کالری پیدا نشد!"

if cond not in m[box_start - 180 : box_start + 10]:
    m = m[:box_start] + cond + m[box_start:]
    with open('lib/main.dart', 'w', encoding='utf-8') as f:
        f.write(m)
    print("✅ باکس کالری مصرفی توی روزهای استراحت کاملاً مخفی شد! 🎉")
else:
    print("ℹ️ شرط از قبل روی باکس کالری اعمال شده بود.")

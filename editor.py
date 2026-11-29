with open('lib/main.dart', 'r', encoding='utf-8') as f:
    m = f.read()

# 1. خاکستری و مشخص کردن دکمه‌ی روزهای استراحت در نوار روزهای هفته
old_chip = """                  selectedColor: isRest ? BMColors.electricBlue : BMColors.neonCyan,
                  label: Text(
                    isRest ? '$dName 😴' : '$dName 💪',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      color: isSel ? Colors.black : bmTextColor,
                    ),
                  ),"""

new_chip = """                  selectedColor: isRest ? Colors.grey.shade700 : BMColors.neonCyan,
                  backgroundColor: isRest ? Colors.grey.withOpacity(0.16) : null,
                  label: Text(
                    isRest ? '$dName (استراحت) 😴' : '$dName 💪',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 11.5,
                      color: isSel ? (isRest ? Colors.white : Colors.black) : (isRest ? bmTextMutedColor : bmTextColor),
                    ),
                  ),"""

assert old_chip in m, "❌ الگوی ChoiceChip روزهای هفته پیدا نشد!"
m = m.replace(old_chip, new_chip, 1)

# 2. بستن کاملِ باشگاه زنده (فازها و حرکات) در روزهای استراحت
old_gym_col = """Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _previewPhase = (_previewPhase == 'warmup') ? null : 'warmup'),"""

new_gym_col = """if (!(bmAiWeeklyWorkouts.isNotEmpty && (bmAiWeeklyWorkouts[bmWorkoutWeekDays[bmSelectedWorkoutDayIdx.clamp(0, 6)]]?['is_rest'] ?? true) == true)) Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _previewPhase = (_previewPhase == 'warmup') ? null : 'warmup'),"""

assert old_gym_col in m, "❌ الگوی شروع باشگاه زنده پیدا نشد!"
m = m.replace(old_gym_col, new_gym_col, 1)

with open('lib/main.dart', 'w', encoding='utf-8') as f:
    f.write(m)
print("✅ باگ روز استراحت توی باشگاه زنده کاملاً فیکس شد! 🎉")

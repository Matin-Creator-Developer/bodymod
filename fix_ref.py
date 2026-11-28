import os, re

p = os.path.expanduser("~/bodymod/lib/main.dart")
with open(p, "r", encoding="utf-8") as f:
    s = f.read()

s, n1 = re.subn(
    r"Future\?>\s+loginWithNativeGoogle\(\s*BuildContext\s+context,?\s*\)\s+async\s*\{",
    "Future?> loginWithNativeGoogle(\n    BuildContext context, {\n    String referralCode = '',\n  }) async {",
    s,
    count=1
)

s, n2 = re.subn(
    r"(Future>\s+verifyPhoneOtp\([\s\S]*?required\s+String\s+otpCode,)(\s*\}\)\s+async\s*\{)",
    r"\1\n    String referralCode = '',\2",
    s,
    count=1
)

with open(p, "w", encoding="utf-8") as f:
    f.write(s)

print(f"✅ گوگل: {n1} | ✅ موبایل: {n2}")

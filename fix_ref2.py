import os

p = os.path.expanduser("~/bodymod/lib/main.dart")
with open(p, "r", encoding="utf-8") as f:
    s = f.read()

# 1. فیکس کردن loginWithNativeGoogle
idx1 = s.find("loginWithNativeGoogle(")
if idx1 != -1:
    end1 = s.find(") async {", idx1)
    if end1 != -1 and "referralCode" not in s[idx1:end1]:
        sig1 = s[idx1:end1]
        if "context," in sig1:
            new_sig1 = sig1.replace("context,", "context, {String referralCode = ''}", 1)
        else:
            new_sig1 = sig1.replace("context", "context, {String referralCode = ''}", 1)
        s = s[:idx1] + new_sig1 + s[end1:]
        print("✅ تابع loginWithNativeGoogle با موفقیت فیکس شد!")
    else:
        print("ℹ️ loginWithNativeGoogle یا قبلاً فیکس شده یا پیدا نشد.")

# 2. فیکس کردن verifyPhoneOtp
idx2 = s.find("verifyPhoneOtp(")
if idx2 != -1:
    end2 = s.find("async {", idx2)
    if end2 != -1 and "referralCode" not in s[idx2:end2]:
        sig2 = s[idx2:end2]
        if "required String otpCode," in sig2:
            new_sig2 = sig2.replace("required String otpCode,", "required String otpCode, String referralCode = '',", 1)
            s = s[:idx2] + new_sig2 + s[end2:]
            print("✅ تابع verifyPhoneOtp با موفقیت فیکس شد!")
        else:
            print("⚠️ خط otpCode توی verifyPhoneOtp پیدا نشد!")
    else:
        print("ℹ️ verifyPhoneOtp یا قبلاً فیکس شده یا پیدا نشد.")

with open(p, "w", encoding="utf-8") as f:
    f.write(s)

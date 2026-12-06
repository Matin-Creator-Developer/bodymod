fa_seo = """  <link rel="canonical" href="https://bodymod.matin-mohammadi.ir/fa.index.html">
  <link rel="alternate" hreflang="fa" href="https://bodymod.matin-mohammadi.ir/fa.index.html">
  <link rel="alternate" hreflang="en" href="https://bodymod.matin-mohammadi.ir/en.index.html">
  <link rel="alternate" hreflang="x-default" href="https://bodymod.matin-mohammadi.ir/">
  <meta property="og:title" content="BodyMod | بادی‌مود (بادی مود): بدن مود شده">
  <meta property="og:description" content="دستیار هوشمند تناسب اندام، کالری‌شمار آفلاین و مربی هوش مصنوعی بادی‌مود (بادیمود).">
  <meta property="og:type" content="website">
  <meta property="og:url" content="https://bodymod.matin-mohammadi.ir/fa.index.html">
</head>"""

en_seo = """  <meta name="keywords" content="BodyMod, Body Mod, AI Fitness Coach, Offline Calorie Tracker, Workout Planner, Matin Mohammadi">
  <link rel="canonical" href="https://bodymod.matin-mohammadi.ir/en.index.html">
  <link rel="alternate" hreflang="en" href="https://bodymod.matin-mohammadi.ir/en.index.html">
  <link rel="alternate" hreflang="fa" href="https://bodymod.matin-mohammadi.ir/fa.index.html">
  <link rel="alternate" hreflang="x-default" href="https://bodymod.matin-mohammadi.ir/">
  <meta property="og:title" content="BodyMod | AI Fitness & Offline Calorie Tracker">
  <meta property="og:description" content="BodyMod (Body Mod) — Smart AI fitness companion, offline calorie counter, and 3D gym workout app.">
  <meta property="og:type" content="website">
  <meta property="og:url" content="https://bodymod.matin-mohammadi.ir/en.index.html">
</head>"""

for fname, seo_block in (("fa.index.html", fa_seo), ("en.index.html", en_seo)):
    with open(fname, "r", encoding="utf-8") as f:
        html = f.read()

    if 'rel="canonical"' not in html:
        html = html.replace("</head>", seo_block, 1)
        with open(fname, "w", encoding="utf-8") as f:
            f.write(html)
        print(f"✅ سئوی حرفه‌ای به {fname} اضافه شد!")
    else:
        print(f"⚠️ {fname} قبلاً سئو شده بود.")

# موقع الاختيار التقني — Technical Selection Website

موقع ثابت يُنشر مجانًا على Cloudflare Workers من هذا المستودع.

## إعدادات Cloudflare Workers Builds
- Project name: `technical-selection`
- Production branch: `main`
- Build command: `python3 build.py`
- Deploy command: `npx wrangler deploy`
- إعدادات الأصول الثابتة في `wrangler.toml` (المجلد `dist`)

الصور محفوظة نصيًا في `assets-b64/` لأن أداة الدفع الحالية نصية، وسكربت `build.py` يفكّها إلى `dist/assets/` وقت النشر. لا تحذف هذا المجلد.

التواصل في الموقع من خلال محمود فقط: 0594243649. لا يوجد بريد إلكتروني منشور في الموقع.

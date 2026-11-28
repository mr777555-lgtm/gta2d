extends Node
class_name L10n

signal changed(lang: String)

var lang := "ar"

var translations := {
	"صحة: 100": "Health: 100",
	"المستوى: 1": "Level: 1",
	"فلوس: $500": "Cash: $500",
	"مطلوب: ☆☆☆☆☆": "Wanted: ☆☆☆☆☆",
	"WASD حركة/قيادة | Mouse تصويب | E سيارة/محل | Shift جري | Space فرامل | 1-6 أسلحة | R تعبئة | P هاتف | Tab خريطة | Q راديو | K حفظ | L تحميل | M موسيقى": "WASD Move/Drive | Mouse Aim | LMB Fire | E Car/Shop | Shift Sprint | Space Handbrake | 1-6 Weapons | R Reload | P Phone | Tab Map | Q Radio | K Save | L Load | M Music | G Language",
	"صحة: %d   درع: %d": "Health: %d   Armor: %d",
	"فلوس: $%d": "Cash: $%d",
	"مطلوب: ": "Wanted: ",
	"سرعة: %d km/h": "Speed: %d km/h",
	"المستوى: %d": "Level: %d",
	"P الهاتف · Tab الخريطة · Q راديو · K حفظ · L تحميل": "P Phone · Tab Map · Q Radio · K Save · L Load · G Language",
	"مسدس": "Pistol",
	"رشاش": "SMG",
	"بندقية": "Shotgun",
	"قناص": "Sniper",
	"قبضة": "Fists",
	"قنبلة": "Grenade",

	"خلصت كل المهمات! مبروك 🎉": "All missions complete! Congrats 🎉",
	"مهمة 1 / 5: قُد أي عربية ووصل للنقطة الصفراء": "Mission 1 / 5: Drive any car to the yellow marker",
	"مهمة 2 / 5: اقضِ على الأعداء (0/3)": "Mission 2 / 5: Eliminate enemies (0/3)",
	"مهمة 3 / 5: افلت من الشرطة - 25 ثانية": "Mission 3 / 5: Escape the police - 25 seconds",
	"مهمة 4 / 5: سباق — 3 نقاط في 50 ثانية": "Mission 4 / 5: Race — 3 checkpoints in 50 seconds",
	"مهمة 5 / 5: العملية الأخيرة — اقضِ على 5 أعداء (0/5)": "Mission 5 / 5: Final operation — eliminate 5 enemies (0/5)",
	"توصيل السيارة": "Car delivery",
	"مهمة 3 / 5: افلت من الشرطة - %d ث": "Mission 3 / 5: Escape the police - %ds",
	"الهروب من الشرطة": "Police escape",
	"مهمة 4 / 5: سباق — نقطة %d/3 - %d ث": "Mission 4 / 5: Race — checkpoint %d/3 - %ds",
	"فشل السباق — هتعيش المحاولة": "Race failed — try again",
	"سباق المدينة": "City race",
	"مهمة 5 / 5: العملية الأخيرة": "Mission 5 / 5: Final operation",
	"مهمة 2 / 5": "Mission 2 / 5",
	"%s: اقضِ على الأعداء (%d/%d)": "%s: Eliminate enemies (%d/%d)",
	"مهمة 5 / 5: العملية الأخيرة: اقضِ على الأعداء (%d/%d)": "Mission 5 / 5: Final operation: Eliminate enemies (%d/%d)",
	"مهمة 2 / 5: اقضِ على الأعداء (%d/%d)": "Mission 2 / 5: Eliminate enemies (%d/%d)",
	"العملية الأخيرة": "Final operation",
	"تصفية الأعداء": "Enemy cleanup",

	"الهاتف — P للإغلاق": "Phone — P to close",
	"مهمة جانبية": "Side mission",
	"استدعاء تاكسي": "Call a taxi",
	"رشوة الشرطة ($600)": "Bribe police ($600)",
	"علاج سريع ($150)": "Quick heal ($150)",
	"شراء ذخيرة ($400)": "Buy ammo ($400)",
	"المحطة التالية": "Next station",
	"إحصائياتي وإنجازاتي": "Stats & achievements",
	"حفظ الآن": "Save now",
	"تحميل": "Load",
	"إغلاق": "Close",

	"المطر نزل ... خلي بالك من الطريق": "Rain started ... watch the road",
	"+%d$ دخل ثابت": "+%d$ passive income",
	"طلب مخفي! +500$  (%d/8)": "Hidden package! +500$  (%d/8)",
	"قفزة ناجحة!": "Nice stunt!",
	"اشتريت %s — +$100/دقيقة": "Bought %s — +$100/min",
	"في مهمة جانبية شغالة بالفعل": "A side mission is already active",
	"تاكسي جاي": "Taxi incoming",
	"مش مطلوب": "Not wanted",
	"فلوسك مش كفاية": "Not enough cash",
	"اترشيت — النجوم راحت": "Bribed — stars cleared",
	"الراديو: ": "Radio: ",
	"اتقبض عليك! خسرت فلوسك": "Busted! You lost cash",
	"انطر ... هترجع بعد ثانيتين": "Wait ... you'll respawn in 2 seconds",
	"اشتريت عربية جديدة! اضغط E": "Bought a new car! Press E",
	"اشتريت ذخيرة +90 لكل سلاح": "Bought ammo +90 for every weapon",
	"اشتريت بيت آمن! هترجع فيه وبيجيب إيجار": "Bought a safehouse! Respawn there + rental income",
	"قرارك: ": "Your choice: ",
	"مش قادر أحفظ!": "Can't save!",
	"ملف الحفظ مش موجود": "No save file found",
	"الحفظ تالف": "Save file corrupted",
	"تم تحميل اللعبة": "Game loaded",
	"معرض عربيات": "Car showroom",
	"محل أسلحة": "Gun store",
	"بيت آمن": "Safehouse",
	"مطعم": "Restaurant",
	"جيم": "Gym",
	"ورشة إصلاح": "Repair garage",
	"مطعم دخل": "Restaurant business",
	"شركة تاكسي": "Taxi company",
	"راديو المدينة": "City Radio",
	"راديو الشارع": "Street Radio",
	"راديو الليل": "Night Radio",

	"Level %d! صحة وطاقة أكتر": "Level %d! More health and stamina",
	"مستوى %d | XP %d | قتلى %d | مهمات %d | أحياء %d/%d | طرود %d/8": "Level %d | XP %d | Kills %d | Missions %d | Zones %d/%d | Packages %d/8",
	"عشرة أعداء": "Ten enemies",
	"خلصت كل المهمات": "All missions complete",
	"10 كم قيادة": "10 km driven",
	"جمعت 10 آلاف": "Earned 10k",
	"خمسة قفزات": "Five stunts",
	"ثمانية طرود مخفية": "Eight hidden packages",
	"سيطرة على حي": "Territory controlled",
	"حي الأحمر": "Red District",
	"حي الأزرق": "Blue District",
	"حي الأخضر": "Green District",
	"سيطرت على %s! +$50/دقيقة": "Captured %s! +$50/min",

	"+صحة %d": "+Health %d",
	"+درع %d": "+Armor %d",
	"+ذخيرة %d": "+Ammo %d",
	"اضغط E: %s  ($%d)": "Press E: %s  ($%d)",
	"فلوسك مش كفاية!": "Not enough cash!",
	"أكلت وجبة — صحة كاملة": "Meal eaten — full health",
	"الجيم: صحة وطاقة قصوى +20": "Gym: max health and stamina +20",
	"اتصلحت العربيّة": "Car repaired",
	"ادخل عربية أولاً": "Enter a car first",

	"توصيل الطلب": "Package delivery",
	"سباق سريع": "Quick race",
	"مهمة جانبية: أوصل الراكب للنقطة الزرقاء  %ds": "Side mission: take the passenger to the blue marker  %ds",
	"تاكسي": "Taxi",
	"مهمة جانبية: أوصل الطلب للنقطة الزرقاء  %ds": "Side mission: deliver the package to the blue marker  %ds",
	"مهمة جانبية: سباق — مرّ على نقطتين بالعربية  %ds": "Side mission: race — pass two checkpoints by car  %ds",
	"مهمة جانبية: التقط الراكب بالتاكسي  %ds": "Side mission: pick up the passenger in a taxi  %ds",
	"مهمة جانبية: اقضِ على 2 من الأعداء  %ds": "Side mission: eliminate 2 enemies  %ds",
	"مهمة جانبية: اقضِ على 2 من الأعداء (%d/2)": "Side mission: eliminate 2 enemies (%d/2)",
	"مطاردة جانبية": "Side chase",
	"فشلت المهمة الجانبية": "Side mission failed",
	"الخريطة — اضغط Tab للإغلاق": "Map — press Tab to close",

	"CHEAT: صحة كاملة": "CHEAT: full health",
	"CHEAT: وضع الإله ": "CHEAT: god mode ",
	"مفعل": "ON",
	"مغلق": "OFF",
	"القناص مقفول — اشترِه من محل الأسلحة": "Sniper locked — buy it at the gun store",
	"انفتح القناص! اضغط 4": "Sniper unlocked! Press 4",

	"؟": "?",
	"اختيار": "Choice",
	"متابعة": "Continue",
	"النهاية": "The End",
	"سالم — الميكانيكي": "Salem — Mechanic",
	"يا بطل، الكابتن فتحي سارق ملفاتي. الملف جوه عربية توصيل ... قُدها للنقطة الصفراء قبل ما يوصل هو.": "Hero, Captain Fathy stole my files. They're inside a delivery car ... drive it to the yellow marker before he gets there.",
	"أوافق — ثقة في سالم": "I'm in — I trust Salem",
	"أطلب ضعف الفلوس وإلا مش هتحرك": "Double the cash or I don't move",
	"سالم: «طلبت زيادة؟ فتحي عرف إنك وراك.»": "Salem: \"You asked for more? Fathy knows you're involved.\"",
	"ليلى — صحفية": "Laila — Journalist",
	"اللى قتلتهم مش عشوائيين ... دول وكلاء فتحي. ساعديني أفهم الشبكة قبل ما يمسح الأدلة.": "The ones you killed weren't random ... they're Fathy's agents. Help me understand the network before he wipes the evidence.",
	"أصدّق ليلى وأشارك المعلومات": "Trust Laila and share intel",
	"أخلص صفقتي وأبيع المعلومة": "Finish my deal and sell the intel",
	"ليلى: «بعت المعلومة؟ تمام ... فتحي هيستقبلك هو.»": "Laila: \"You sold the intel? Fine ... Fathy will be waiting for you.\"",
	"الكابتن فتحي — اللاسلكي": "Captain Fathy — Radio",
	"عندك 3 نجوم دلوقتي. إما تهرب ... أو تقف وتواجهني في الشارع.": "You've got 3 stars now. Either run ... or stop and face me on the street.",
	"ههرب وأرجع أقوى": "I'll escape and come back stronger",
	"هواجه فتحي دلوقتي": "I'll face Fathy now",
	"الراديو: «ما زلت واقفاً؟ هشوفك في السباق.»": "Radio: \"Still standing? I'll see you in the race.\"",
	"سالم": "Salem",
	"السباق غطاء لنقل الأدلة. اختار طريقة توصل بيها ...": "The race is a cover for moving the evidence. Choose how you deliver it ...",
	"هقود بنفسي": "I'll drive myself",
	"استدعى تاكسي": "Call a taxi",
	"سالم: «هربت بذكاء ... دلوقتي وقت الكابتن.»": "Salem: \"Smart escape ... now it's Captain time.\"",
	"ليلى": "Laila",
	"القرار الأخير: الأدلة تروح للصحافة ... ولا لفتحي؟": "Final call: evidence to the press ... or to Fathy?",
	"أسلّم الأدلة للصحافة": "Give the evidence to the press",
	"أبيعها لفتحي": "Sell it to Fathy",
	"ليلى: «الصحافة نشرت الملف. فتحي اعتقل، والمدينة تنفّست.»\n\nسالم: «عملت الصح يا بطل ... بس الطريق لسه طويل.»": "Laila: \"The press published the file. Fathy was arrested, and the city breathed again.\"\n\nSalem: \"You did good, hero ... but the road is still long.\"",
	"فتحي: «ذكي. الفلوس لك والملف لي.»\n\nليلى (بصوت هادئ): «كان ممكن تكون بطل ...»": "Fathy: \"Smart. The cash is yours, the file is mine.\"\n\nLaila (quietly): \"You could have been a hero ...\"",
	"انتهت المهمات الخمس. قصتك لسه مكتوبة ... جرّب اختيارات تانية في Running من جديد.": "All five missions are done. Your story is still unwritten ... try different choices on a new run.",
	"ثقتك بسالم": "Trusted Salem",
	"طلب زيادة الفلوس": "Asked for more cash",
	"تعاونك مع ليلى": "Worked with Laila",
	"بيع المعلومة": "Sold the intel",
	"هروب ذكي": "Smart escape",
	"مواجهة فتحي": "Faced Fathy",
	"قيادتك بنفسك": "Drove yourself",
	"استدعيت تاكسي": "Called a taxi",
	"الأدلة للصحافة": "Evidence to the press",
	"الأدلة لفتحي": "Evidence to Fathy"
}


func is_arabic() -> bool:
	return lang == "ar"


func toggle() -> void:
	set_lang("en" if lang == "ar" else "ar")


func set_lang(value: String) -> void:
	var next_lang := "en" if value == "en" else "ar"
	if next_lang == lang:
		return
	lang = next_lang
	changed.emit(lang)


func t(text: String, args: Array = []) -> String:
	var out: String = text
	if lang != "ar" and translations.has(text):
		out = str(translations[text])
	if args.is_empty():
		return out
	return out % args

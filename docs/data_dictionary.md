الوظيفة: تعريف كل متغير رح نستخدمه بالمشروع بالتفصيل.

يعني مش بس نحكي إنه عنا Mood، لازم نحدد نوعه وقيمه ومعناه.

مثال:
Field	Type	Range	Required	Description
mood	Integer	1–5	Draft: Yes	Self-reported mood
energy	Integer	1–5	Draft: Yes	Self-reported energy
sleep_hours	Float	0–24	Draft: Yes	Sleep in last 24h
stress	Integer	1–5	No	Stress level
checkin_date	Date	ISO Date	Yes	Check-in date

هذا الملف يعتبر أساس تصميم قاعدة البيانات والـ API والـ ML Dataset.
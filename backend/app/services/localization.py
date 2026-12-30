"""Deterministic presentation; never translate or generate clinical text at runtime."""
REASONS = {
    "سجّلتِ نومًا قليلًا في 3 من آخر 5 أيام": "Your recent check-ins include several entries with low sleep.",
    "طاقتك منخفضة وتشعرين بالوحدة في الأيام الأخيرة": "Your recent check-ins included low energy and loneliness.",
    "مستوى التوتر مرتفع في الأيام الأخيرة": "Your recent check-ins included higher stress.",
    "اخترتِ هذا الموضوع ضمن المواضيع التي تحتاجين دعماً فيها": "You selected this topic as an area where you would like support.",
    "اخترتِ هذا الموضوع في تقييم اليوم": "You selected this topic in today's check-in.",
}
EXPLANATIONS = {
    "time": ("مدة الاقتراح ضمن الوقت الذي اخترتِه.", "The suggestion fits the time you selected."),
    "support": ("ذكرتِ توفر شخص للمساعدة اليوم.", "You indicated that someone can help today."),
    "preference": ("نوع الاقتراح يطابق تفضيلك اليوم.", "The suggestion type matches your preference today."),
    "topic": ("موضوع الاقتراح يطابق اهتماماتك.", "The suggestion matches your interests."),
}
def card(item, lang="ar"):
    result = dict(item)
    result.update(title=item.get(f"title_{lang}", ""), content=item.get(f"content_{lang}", ""))
    if lang == "en":
        result["reason"] = REASONS.get(item.get("reason"), "") if item.get("reason") else ""
    result["explanations"] = [EXPLANATIONS[k][lang == "en"] for k in item.get("explanation_codes", []) if k in EXPLANATIONS]
    result.pop("explanation_codes", None)
    return result

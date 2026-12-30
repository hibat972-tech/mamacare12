"""Safety rules. The application never diagnoses; these are fixed, reviewable rules."""


def epds_safety_check(answers: list[int], cutoff: int | None = None) -> dict:
    """answers: 10 scored values (0-3), reverse scoring already applied.

    Item 10 (index 9) asks about thoughts of self-harm: any value above 0
    triggers safety mode immediately, regardless of the total score.
    `cutoff` must come from an approved reference and a specialist (None = not set).
    """
    if len(answers) != 10 or any(a not in (0, 1, 2, 3) for a in answers):
        raise ValueError("EPDS needs exactly 10 answers, each scored 0-3")
    total = sum(answers)
    item10_flag = answers[9] > 0
    cutoff_reached = None if cutoff is None else total >= cutoff
    return {
        "total_score": total,
        "item10_flag": item10_flag,
        "cutoff_reached": cutoff_reached,
        "safety_mode": item10_flag or bool(cutoff_reached),
    }


# Draft text for the safety screen. It does not diagnose and it gives no phone numbers yet.
# A specialist must review the wording and add the local emergency and referral contacts.
SAFETY_MESSAGE = {
    "ar": {
        "title": "نحن بجانبك",
        "body": "الإجابات التي أرسلتِها تجعلنا نريد أن نطمئن عليك. من فضلك تحدّثي اليوم مع طبيبك أو مع شخص تثقين به. "
                "وإذا شعرتِ أنك قد تؤذين نفسك أو أنك في خطر الآن، فاتصلي بالطوارئ فورًا أو اطلبي من شخص قريب أن يبقى معك.",
        "note": "هذا التطبيق لا يشخّص أي حالة، وليس بديلًا عن الطبيب.",
    },
    "en": {
        "title": "We are with you",
        "body": "Your answers make us want to check on you. Please talk today with your doctor or with someone you trust. "
                "If you feel you might hurt yourself or you are in danger right now, call emergency services immediately "
                "or ask someone close to stay with you.",
        "note": "This application does not diagnose any condition and does not replace a doctor.",
    },
}


def safety_message(lang: str = "ar") -> dict:
    return {**SAFETY_MESSAGE["en" if lang == "en" else "ar"], "reviewed": False}

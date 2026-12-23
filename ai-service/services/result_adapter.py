"""Turns the output of calculer_matching() into the shape the Flutter app reads."""

PRIORITIES = {"haute": "high", "moyenne": "medium", "basse": "low"}


def required_skills(offer_json: dict) -> list:
    names = [c.get("nom", "") for c in offer_json.get("competences_requises") or []]
    return list(dict.fromkeys(n for n in names if n))


def adapt(raw: dict) -> dict:
    return {
        "score": round(raw["score_global"] * 100, 1),  # engine returns 0..1
        "detail": [
            {
                "skill": d["requise"],
                "matched_as": d["matchee"],
                "similarity": max(0.0, min(1.0, d["similarite"])),
                "level_ok": d["niveau_ok"],
            }
            for d in raw["detail"]
        ],
        "missing": raw["competences_manquantes"],
        "recommendations": [
            {
                "skill": r["competence"],
                "priority": PRIORITIES.get(r["priorite"], "medium"),
                "reason": r["raison"],
                "actions": [
                    {
                        "type": a.get("type", ""),
                        "title": a.get("titre", ""),
                        "platform": a.get("plateforme", ""),
                        "duration": a.get("duree", ""),
                    }
                    for a in r["actions"]
                ],
            }
            for r in raw.get("recommandations", [])
        ],
        "categories": {},
    }

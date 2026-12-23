from fastapi import APIRouter, Body , HTTPException

from services.matching_engine import calculer_matching
from models.dto import MatchJsonPayload, MatchRequest

router = APIRouter()


@router.post("/json-to-json")
def match_json_to_json(payload: MatchJsonPayload):
    """Correspond à AIClientService.calculerMatching(Object, Object) côté Java."""
    return calculer_matching(payload.cv_json, payload.offre_json)


@router.post("/competences")
def match_competences(payload: MatchRequest):
    """
    Correspond au MatchRequest Java construit par construireMatchRequest()
    (PipelineService.lancerPipeline / CandidatureService.postuler) — le
    matching structuré séparé du flux json-to-json.

    NB: il manque encore côté Java la méthode
    AIClientService.calculerMatching(MatchRequest) qui appellerait cette
    route (POST vers /match/competences). Dis-moi si tu veux que je l'ajoute.
    """
    cv_json = {
        "competences_techniques": [
            c.model_dump(by_alias=False) for c in payload.profil_competences
        ]
    }
    offre_json = {
        "competences_requises": [
            c.model_dump(by_alias=False) for c in payload.offre_competences
        ]
    }
    return calculer_matching(cv_json, offre_json)

@router.post("/cv-vers-offres")
async def match_cv_vers_offres(payload: dict = Body(...)):
    """
    Reçoit le cv_json et une liste d'offres_json depuis Spring Boot.
    Retourne les offres classées par score décroissant.
    """
    cv_json = payload.get("cv_json", {})
    offres = payload.get("offres", [])  # liste de {offre_id, offre_json}

    if not cv_json or not offres:
        raise HTTPException(status_code=400, detail="cv_json et offres requis")

    resultats = []
    for item in offres:
        offre_id = item.get("offre_id")
        offre_json = item.get("offre_json")

        if not offre_json:
            continue

        try:
            result = calculer_matching(cv_json, offre_json)
            resultats.append({
                "offre_id": offre_id,
                "titre": offre_json.get("titre", ""),
                "score_global": result["score_global"],
                "competences_manquantes": result["competences_manquantes"],
                "detail": result["detail"],
                "recommandations": result.get("recommandations", []),
            })
        except Exception as e:
            print(f"Erreur matching offre [{offre_id}] : {e}")

    # Trier par score décroissant
    resultats.sort(key=lambda x: x["score_global"], reverse=True)

    return {"suggestions": resultats}
from fastapi import APIRouter, File, HTTPException, UploadFile

from models.dto import CVExtrait, OffreExtraite, OffreTextePayload
from services.nlp_extraction import extraire_cv, extraire_offre
from services.pdf_extractor import extraire_texte_pdf

router = APIRouter()


@router.post("/cv", response_model=CVExtrait)
async def endpoint_extraire_cv(file: UploadFile = File(...)):
    """
    Extrait les informations structurées d'un CV PDF.
    Retourne un JSON prêt à être stocké en DB par Spring Boot.
    """
    if not (file.filename or "").endswith(".pdf"):
        raise HTTPException(status_code=415, detail="Seuls les fichiers PDF sont acceptés.")

    contenu = await file.read()
    texte   = extraire_texte_pdf(contenu)

    if not texte or len(texte) < 30:
        raise HTTPException(status_code=422, detail="PDF vide ou illisible.")

    return extraire_cv(texte)


@router.post("/offre", response_model=OffreExtraite)
async def endpoint_extraire_offre(payload: OffreTextePayload):
    """
    Extrait les informations structurées d'une offre d'emploi (texte brut).
    Retourne un JSON prêt à être stocké en DB par Spring Boot.
    """
    if not payload.texte or len(payload.texte) < 20:
        raise HTTPException(status_code=400, detail="Texte trop court ou manquant.")
    print("extraction")
    return extraire_offre(payload.texte)
from pydantic import BaseModel
from typing import Optional


# ── CV ────────────────────────────────────────────────────────────────────────

class CompetenceProfil(BaseModel):
    nom: str
    niveau_estime: str = "intermediaire"
    annees_pratique: float = 0.0


class Diplome(BaseModel):
    intitule: str
    niveau: str
    annee: Optional[int] = None


class Langue(BaseModel):
    langue: str
    niveau: str


class CVExtrait(BaseModel):
    competences_techniques: list[CompetenceProfil] = []
    competences_soft: list[str] = []
    annees_experience_totale: float = 0.0
    diplomes: list[Diplome] = []
    langues: list[Langue] = []
    texte_brut: str = ""


# ── Offre ─────────────────────────────────────────────────────────────────────

class CompetenceOffre(BaseModel):
    nom: str
    niveau_requis: str = "intermediaire"
    obligatoire: bool = True
    poids: float = 1.0


class OffreExtraite(BaseModel):
    titre: str = ""
    competences_requises: list[CompetenceOffre] = []
    annees_experience_requises: float = 0.0
    type_contrat: str = "CDI"


# ── Matching ──────────────────────────────────────────────────────────────────

class CompetenceMatch(BaseModel):
    requise: str
    matchee: Optional[str] = None
    similarite: float
    niveau_ok: bool


class MatchResult(BaseModel):
    score_global: float
    detail: list[CompetenceMatch]
    competences_manquantes: list[str]

class MatchRequest(BaseModel):
    profil_competences: list[CompetenceProfil]
    offre_competences: list[CompetenceOffre]    


# ── Requêtes entrantes ────────────────────────────────────────────────────────

class OffreTextePayload(BaseModel):
    texte: str


class MatchJsonPayload(BaseModel):
    cv_json: dict
    offre_json: dict

class ActionRecommandation(BaseModel):
    type: str         # "formation", "certification", "pratique", "recherche"
    titre: str
    plateforme: str
    duree: Optional[str] = None

class Recommandation(BaseModel):
    competence: str
    priorite: str     # "haute", "moyenne", "basse"
    raison: str
    actions: list[ActionRecommandation]

class MatchResultAvecRecommandations(BaseModel):
    score_global: float
    detail: list[CompetenceMatch]
    competences_manquantes: list[str]
    recommandations: list[Recommandation] = []
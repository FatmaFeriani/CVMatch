"""
Moteur de matching sémantique.
Reçoit deux dicts JSON (cv_json, offre_json) et retourne un MatchResult.
Utilise sentence-transformers + TF-IDF hybride.
"""
import unicodedata
from functools import lru_cache
from services import recommendation_service
from services.embedding_store import get_vector
import numpy as np
from scipy.optimize import linear_sum_assignment
from sentence_transformers import SentenceTransformer
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

from models.dto import CompetenceMatch, MatchResult

SEUIL_SIMILARITE    = 0.60
PENALITE_NIVEAU     = 0.75   # malus si niveau candidat < niveau requis
POIDS_LEXICAL       = 0.25   # part TF-IDF dans la similarité hybride
NIVEAUX             = {"debutant": 1, "intermediaire": 2, "avance": 3, "expert": 4}

# ── Chargement du modèle (une seule fois au démarrage) ───────────────────────
print("Chargement du modèle d'embeddings…")
MODELE = "paraphrase-multilingual-MiniLM-L12-v2"
_model = SentenceTransformer(MODELE)
print("Modèle prêt ✅")




def _normaliser(texte: str) -> str:
    nfd = unicodedata.normalize("NFD", texte or "")
    return "".join(c for c in nfd if unicodedata.category(c) != "Mn").lower().strip()


def _niveau_score(niveau: str | None) -> int:
    return NIVEAUX.get(_normaliser(niveau or ""), 2)


@lru_cache(maxsize=8192)
def _embed(texte: str) -> tuple[float, ...]:
    # Lu dans PostgreSQL ; calculé et enregistré la première fois.
    encoder = lambda t: _model.encode(t, normalize_embeddings=True).tolist()
    return tuple(get_vector(MODELE, texte, encoder))


def _sim_exacte(nom_offre: str, nom_profil: str, sim: float) -> float:
    """Garantit 1.0 pour un match exact (insensible à la casse / accents)."""
    return 1.0 if _normaliser(nom_offre) == _normaliser(nom_profil) else sim


# ── Matrice hybride ───────────────────────────────────────────────────────────

def _matrice_hybride(
    textes_offre: list[str],
    textes_cv: list[str],
    noms_offre: list[str],
    noms_cv: list[str],
) -> np.ndarray:
    emb_o = np.array([_embed(t) for t in textes_offre])
    emb_c = np.array([_embed(t) for t in textes_cv])
    sim_sem = cosine_similarity(emb_o, emb_c)

    vect = TfidfVectorizer(analyzer="char_wb", ngram_range=(2, 4))
    tfidf = vect.fit_transform(noms_offre + noms_cv)
    sim_lex = cosine_similarity(
        tfidf[: len(noms_offre)],
        tfidf[len(noms_offre) :],
    )

    return (1 - POIDS_LEXICAL) * sim_sem + POIDS_LEXICAL * sim_lex


# ── Point d'entrée principal ──────────────────────────────────────────────────

def calculer_matching(cv_json: dict, offre_json: dict) -> dict:
    """
    Calcule le score de matching entre un CV et une offre.

    Les deux paramètres sont les dicts JSON tels qu'ils sont stockés en DB
    par Spring Boot (sortie de l'extraction NLP).
    """
    comp_cv    = cv_json.get("competences_techniques", [])
    comp_offre = offre_json.get("competences_requises", [])

    # Toujours retourner un dict de la même forme (les routes lisent result["..."])
    if not comp_offre:
        vide = MatchResult(score_global=0.0, detail=[], competences_manquantes=[])
        return {**vide.model_dump(), "recommandations": []}

    if not comp_cv:
        manquantes = [c.get("nom", "") for c in comp_offre]
        vide = MatchResult(
            score_global=0.0,
            detail=[
                CompetenceMatch(
                    requise=c.get("nom", ""),
                    matchee=None,
                    similarite=0.0,
                    niveau_ok=False,
                )
                for c in comp_offre
            ],
            competences_manquantes=manquantes,
        )
        return {
            **vide.model_dump(),
            "recommandations": recommendation_service.generer_recommandations(
                detail=[], competences_manquantes=manquantes, comp_offre=comp_offre
            ),
        }

    noms_cv    = [c.get("nom", "") for c in comp_cv]
    noms_offre = [c.get("nom", "") for c in comp_offre]

    # On compare les noms seuls : des mots communs ("niveau intermediaire ...")
    # rapprocheraient des compétences sans rapport. Le niveau est vérifié plus bas.
    matrice = _matrice_hybride(noms_offre, noms_cv, noms_offre, noms_cv)

    # ── Assignation greedy (une compétence offre → meilleure compétence CV) ──
    detail: list[CompetenceMatch] = []
    score_total = 0.0
    poids_total = 0.0
    manquantes: list[str] = []

    for i, comp_o in enumerate(comp_offre):
        poids = float(comp_o.get("poids", 1.0))
        poids_total += poids

        meilleur_idx  = int(np.argmax(matrice[i]))
        sim_brute     = float(matrice[i, meilleur_idx])
        meilleure_sim = _sim_exacte(
            comp_o.get("nom", ""),
            noms_cv[meilleur_idx],
            sim_brute,
        )

        if meilleure_sim >= SEUIL_SIMILARITE:
            comp_c   = comp_cv[meilleur_idx]
            niveau_ok = (
                _niveau_score(comp_c.get("niveau_estime"))
                >= _niveau_score(comp_o.get("niveau_requis"))
            )
            score_comp = meilleure_sim * (1.0 if niveau_ok else PENALITE_NIVEAU)
            score_total += score_comp * poids

            detail.append(CompetenceMatch(
                requise   = comp_o.get("nom", ""),
                matchee   = comp_c.get("nom", ""),
                similarite = round(meilleure_sim, 4),
                niveau_ok  = niveau_ok,
            ))
        else:
            manquantes.append(comp_o.get("nom", ""))
            detail.append(CompetenceMatch(
                requise   = comp_o.get("nom", ""),
                matchee   = None,
                similarite = round(meilleure_sim, 4),
                niveau_ok  = False,
            ))

    score_global = round(score_total / poids_total, 4) if poids_total > 0 else 0.0

    result = MatchResult(
        score_global=score_global,
        detail=detail,
        competences_manquantes=manquantes,
    )

    # Génération des recommandations
    recommandations = recommendation_service.generer_recommandations(
        detail=[d.model_dump() for d in detail],
        competences_manquantes=manquantes,
        comp_offre=comp_offre
    )

    # Retourner dict enrichi avec recommandations
    return {
        **result.model_dump(),
        "recommandations": recommandations
    }
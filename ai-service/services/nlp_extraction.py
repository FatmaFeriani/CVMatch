"""
Extraction NLP hybride — 100 % déterministe, sans LLM.
Combine matching par liste de référence + patterns contextuels (spaCy).
"""
import re
import unicodedata
import logging
from typing import Optional

import spacy

from models.dto import (
    CompetenceProfil, CompetenceOffre,
    CVExtrait, OffreExtraite,
    Diplome, Langue,
)

# ── Chargement du modèle spaCy (une seule fois) ───────────────────────────────
try:
    nlp = spacy.load("fr_core_news_lg")
except OSError:
    # Fallback modèle léger si le grand n'est pas installé
    try:
        nlp = spacy.load("fr_core_news_sm")
    except OSError:
        logging.warning(
            "No French spaCy model is installed; using a blank French pipeline. "
            "Install fr_core_news_sm for better CV extraction."
        )
        nlp = spacy.blank("fr")


# ── Référentiels ──────────────────────────────────────────────────────────────

COMPETENCES_TECH: set[str] = {
    # Langages
    "java", "python", "javascript", "typescript", "c#", "c++", "go",
    "rust", "php", "ruby", "scala", "kotlin", "swift", "r", "matlab",
    # Backend
    "spring boot", "spring", "django", "fastapi", "flask", "express",
    "nestjs", "laravel", ".net", "rails", "quarkus", "micronaut",
    # Frontend
    "react", "vue", "angular", "next.js", "nuxt", "svelte",
    "html", "css", "sass", "tailwind", "bootstrap",
    # Bases de données
    "postgresql", "mysql", "mongodb", "redis", "elasticsearch",
    "oracle", "cassandra", "dynamodb", "sqlite", "mariadb",
    "pgvector", "pinecone", "weaviate",
    # DevOps / Cloud
    "docker", "kubernetes", "jenkins", "gitlab ci", "github actions",
    "terraform", "ansible", "aws", "azure", "gcp", "linux", "nginx",
    # Data / IA
    "tensorflow", "pytorch", "scikit-learn", "pandas", "numpy",
    "kafka", "rabbitmq", "airflow", "spark", "hadoop",
    "langchain", "huggingface", "openai",
    # API / Archi
    "rest api", "graphql", "grpc", "microservices", "soap",
    # Outils
    "git", "maven", "gradle", "webpack", "vite",
    "jira", "confluence", "figma", "postman", "swagger",
    # ORM / data access
    "hibernate", "jpa", "jdbc", "mybatis",
    # Runtime
    "node.js", "deno", "bun",
    # Test
    "selenium", "cypress", "jest", "junit", "pytest",
    # BI
    "power bi", "tableau", "looker", "excel", "sap",
    # Mobile / divers
    "flutter", "dart", "android", "ios", "react native", "firebase",
    "ci/cd", "github",
    # Méthodes
    "agile", "scrum", "kanban", "devops", "tdd", "bdd",
}

# Autres écritures d'une même compétence
ALIAS: dict[str, list[str]] = {
    "rest api": ["rest apis", "api rest", "apis rest", "restful"],
    "node.js": ["nodejs", "node js"],
    "react": ["reactjs", "react.js"],
    "postgresql": ["postgres"],
    "vue": ["vuejs", "vue.js"],
    "angular": ["angularjs"],
    "scikit-learn": ["sklearn"],
    "microservices": ["micro-services"],
    "ci/cd": ["ci / cd", "ci-cd"],
}

# Mots courants : reconnus seulement avec cette casse exacte ("vue" ≠ "Vue")
CASSE_STRICTE: dict[str, str] = {"r": "R", "go": "Go", "vue": "Vue"}

AFFICHAGE: dict[str, str] = {
    "javascript": "JavaScript", "typescript": "TypeScript", "postgresql": "PostgreSQL",
    "mysql": "MySQL", "mongodb": "MongoDB", "fastapi": "FastAPI", "node.js": "Node.js",
    "rest api": "REST API", "ci/cd": "CI/CD", "ios": "iOS", "aws": "AWS", "gcp": "GCP",
    "sql": "SQL", "html": "HTML", "css": "CSS", "github": "GitHub", "graphql": "GraphQL",
    "jpa": "JPA", "jdbc": "JDBC", "php": "PHP", "tdd": "TDD", "bdd": "BDD", "sap": "SAP",
    ".net": ".NET", "pytorch": "PyTorch", "tensorflow": "TensorFlow",
}


def _motif(terme: str, strict: bool) -> re.Pattern:
    """Mot entier uniquement : "git" ne doit pas être trouvé dans "digital"."""
    avant = "" if terme.startswith(".") else r"(?<![\w+#])"
    if strict:  # exclut aussi "R&D", "16 Go", "point de Vue"
        avant = r"(?<![\w+#&'’-])(?<!\d )(?<!de )"
        return re.compile(avant + re.escape(terme) + r"(?![\w+#&'’-])")
    return re.compile(avant + re.escape(terme) + r"(?![\w+#])", re.IGNORECASE)


INDICATEURS_NIVEAU: dict[str, list[str]] = {
    "expert":        ["expert", "senior", "lead", "architect", "principal",
                      "10 ans", "9 ans", "8 ans", "7 ans", "10+", "8+"],
    "avance":        ["avancé", "avance", "confirmé", "confirme", "advanced",
                      "6 ans", "5 ans", "4 ans", "3 ans"],
    "intermediaire": ["intermédiaire", "intermediaire", "intermediate",
                      "2 ans", "1 an", "18 mois"],
    "debutant":      ["débutant", "debutant", "junior", "notions", "beginner",
                      "6 mois", "3 mois", "découverte"],
}

SOFT_SKILLS: list[str] = [
    "communication", "leadership", "travail en équipe", "autonomie",
    "rigueur", "organisation", "créativité", "adaptabilité",
    "esprit d'analyse", "gestion de projet", "management",
    "problem solving", "initiative", "proactivité", "polyvalence",
    "sens des responsabilités", "curiosité",
]

LANGUES_REF: dict[str, list[str]] = {
    "Français":  ["français", "french", "francais"],
    "Anglais":   ["anglais", "english", "anglophone"],
    "Arabe":     ["arabe", "arabic"],
    "Espagnol":  ["espagnol", "spanish"],
    "Allemand":  ["allemand", "german"],
    "Italien":   ["italien", "italian"],
    "Portugais": ["portugais", "portuguese"],
}

NIVEAUX_LANGUES: dict[str, list[str]] = {
    "bilingue":      ["bilingue", "natif", "maternelle", "native", "c2"],
    "courant":       ["courant", "fluent", "professionnel", "c1", "b2"],
    "intermediaire": ["intermédiaire", "b1", "conversationnel"],
    "notions":       ["notions", "scolaire", "débutant", "a1", "a2"],
}

DIPLOMES_PATTERNS: list[tuple[str, str]] = [
    (r"(doctorat|phd|thèse\s+de\s+doctorat)[^\n]{0,80}", "Doctorat"),
    (r"(master\s*2|mastère|m2|msc|master\s+recherche)[^\n]{0,80}", "Master 2"),
    (r"(master\s*1|m1)[^\n]{0,80}", "Master 1"),
    (r"(master|mba)[^\n]{0,80}", "Master"),
    (r"(ingénieur|ingenieur|école\s+d.ingénieurs?|diplôme\s+d.ingénieur)[^\n]{0,80}", "Ingénieur"),
    (r"(licence\s+professionnelle|lp)[^\n]{0,80}", "Licence Pro"),
    (r"(licence|bachelor|bsc|l3)[^\n]{0,80}", "Licence"),
    (r"(bts|dut|iut)[^\n]{0,80}", "BTS/DUT"),
    (r"(bac\s*\+\s*\d)[^\n]{0,80}", "Bac+"),
]


# ── Helpers ───────────────────────────────────────────────────────────────────

def _normaliser(texte: str) -> str:
    nfd = unicodedata.normalize("NFD", texte)
    return "".join(c for c in nfd if unicodedata.category(c) != "Mn").lower().strip()


def _contexte(texte: str, idx: int, avant: int = 120, apres: int = 120) -> str:
    return texte[max(0, idx - avant): idx + apres].lower()


def _detecter_niveau(ctx: str) -> str:
    for niveau, indicateurs in INDICATEURS_NIVEAU.items():
        if any(ind in ctx for ind in indicateurs):
            return niveau
    return "intermediaire"


def _extraire_annees_contexte(ctx: str) -> Optional[float]:
    for pattern in [
        r"(\d+)\s*\+?\s*ans?\s*d.expérience",
        r"(\d+)\s*years?\s*of\s*experience",
        r"depuis\s*(\d+)\s*ans?",
    ]:
        m = re.search(pattern, ctx)
        if m:
            return float(m.group(1))
    return None


# ── Extraction compétences ────────────────────────────────────────────────────

def _extraire_competences_liste(texte: str, pour_offre: bool) -> list[dict]:
    """Matching par mot entier sur la liste de référence COMPETENCES_TECH."""
    resultats: list[dict] = []
    reste = texte  # les passages déjà reconnus sont masqués ("spring boot" ≠ "spring")

    termes = [(t, comp) for comp in COMPETENCES_TECH for t in [comp, *ALIAS.get(comp, [])]]
    vues: set[str] = set()

    # Du plus long au plus court
    for terme, comp in sorted(termes, key=lambda x: (-len(x[0]), x[0])):
        strict = terme in CASSE_STRICTE
        motif = _motif(CASSE_STRICTE.get(terme, terme), strict)
        m = motif.search(reste)
        if not m:
            continue
        reste = motif.sub(lambda x: "\x00" * len(x.group()), reste)
        if comp in vues:
            continue
        vues.add(comp)

        ctx = _contexte(texte, m.start())
        niveau = _detecter_niveau(ctx)
        nom = AFFICHAGE.get(comp, comp.title())

        if pour_offre:
            obligatoire = any(x in ctx for x in [
                "obligatoire", "requis", "indispensable", "must have", "required",
            ])
            souhaite = any(x in ctx for x in [
                "souhaité", "apprécié", "un plus", "nice to have", "optionnel",
            ])
            resultats.append({
                "nom": nom,
                "niveau_requis": niveau,
                "obligatoire": obligatoire or not souhaite,
                "poids": 1.0 if (obligatoire or not souhaite) else 0.6,
            })
        else:
            resultats.append({
                "nom": nom,
                "niveau_estime": niveau,
                "annees_pratique": _extraire_annees_contexte(ctx) or 0.0,
            })

    return resultats


def _extraire_competences_contextuelles(texte: str, pour_offre: bool) -> list[dict]:
    """Détecte les compétences non listées via patterns linguistiques."""
    # Jusqu'à 3 mots commençant par une majuscule, sur la même ligne
    nom_outil = r"([A-Z][\w+#.]*(?:[ \t]+[A-Z][\w+#.]*){0,2})"
    patterns = [
        r"(?i:maîtrise)[ \t]+(?:de[ \t]+)?" + nom_outil,
        r"(?i:expérience)[ \t]+(?:avec|en|sur)[ \t]+" + nom_outil,
        r"(?i:connaissances?)[ \t]+(?:de[ \t]+)?" + nom_outil,
        r"(?i:utilisation)[ \t]+(?:de[ \t]+)?" + nom_outil,
    ]
    resultats: list[dict] = []
    noms_vus: set[str] = set()

    for pattern in patterns:
        for match in re.finditer(pattern, texte):
            nom = match.group(1).strip().rstrip(".,;:")
            nom_lower = nom.lower()
            if len(nom) < 2 or len(nom) > 30 or nom_lower in noms_vus:
                continue
            if _extraire_competences_liste(nom, False):  # déjà couvert par la liste
                continue

            if pour_offre:
                resultats.append({
                    "nom": nom,
                    "niveau_requis": "intermediaire",
                    "obligatoire": True,
                    "poids": 0.8,
                })
            else:
                resultats.append({
                    "nom": nom,
                    "niveau_estime": "intermediaire",
                    "annees_pratique": 0.0,
                })
            noms_vus.add(nom_lower)

    return resultats


def extraire_competences(texte: str, pour_offre: bool = False) -> list[dict]:
    """Point d'entrée unique — fusionne liste + contextuelles sans doublons."""
    base = _extraire_competences_liste(texte, pour_offre)
    ctx  = _extraire_competences_contextuelles(texte, pour_offre)

    noms_vus = {c["nom"].lower() for c in base}
    for c in ctx:
        if c["nom"].lower() not in noms_vus:
            base.append(c)
            noms_vus.add(c["nom"].lower())

    return base


# ── Autres champs ─────────────────────────────────────────────────────────────

def extraire_soft_skills(texte: str) -> list[str]:
    tl = texte.lower()
    return [s.title() for s in SOFT_SKILLS if s in tl]


def extraire_annees_totale(texte: str) -> float:
    for pattern in [
        r"(\d+)\s*\+?\s*ans?\s*d.expérience",
        r"expérience\s*(?:de\s*)?(\d+)\s*ans?",
        r"(\d+)\+?\s*years?\s*of\s*experience",
    ]:
        m = re.search(pattern, texte.lower())
        if m:
            return float(m.group(1))

    # Fallback : delta entre la plus ancienne et la plus récente année trouvée
    annees = [int(a) for a in re.findall(r"\b(20\d{2}|19\d{2})\b", texte)]
    if len(annees) >= 2:
        return float(max(annees) - min(annees))
    return 0.0


def extraire_diplomes(texte: str) -> list[Diplome]:
    resultats: list[Diplome] = []
    vus: set[str] = set()

    for pattern, niveau in DIPLOMES_PATTERNS:
        for m in re.finditer(pattern, texte.lower()):
            if niveau in vus:
                continue
            ctx = texte[m.start(): m.end() + 60]
            annee_m = re.search(r"(19|20)\d{2}", ctx)
            resultats.append(Diplome(
                intitule=m.group().strip().title()[:120],
                niveau=niveau,
                annee=int(annee_m.group()) if annee_m else None,
            ))
            vus.add(niveau)

    return resultats


def extraire_langues(texte: str) -> list[Langue]:
    tl = texte.lower()
    resultats: list[Langue] = []

    for langue, variantes in LANGUES_REF.items():
        if not any(v in tl for v in variantes):
            continue
        idx = next((tl.find(v) for v in variantes if v in tl), 0)
        ctx = _contexte(texte, idx, 40, 60)
        niveau = "intermediaire"
        for niv, indicateurs in NIVEAUX_LANGUES.items():
            if any(ind in ctx for ind in indicateurs):
                niveau = niv
                break
        resultats.append(Langue(langue=langue, niveau=niveau))

    return resultats


def extraire_titre_offre(texte: str) -> str:
    lignes = [l.strip() for l in texte.strip().split("\n") if l.strip()]
    return lignes[0][:200] if lignes else "Poste non défini"


def extraire_type_contrat(texte: str) -> str:
    tl = texte.lower()
    for contrat in ["alternance", "stage", "freelance", "interim", "cdd", "cdi"]:
        if contrat in tl:
            return contrat.upper()
    return "CDI"


# ── Points d'entrée principaux ────────────────────────────────────────────────

def extraire_cv(texte: str) -> CVExtrait:
    """Pipeline d'extraction complet pour un CV."""
    comps = extraire_competences(texte, pour_offre=False)
    return CVExtrait(
        competences_techniques=[CompetenceProfil(**c) for c in comps],
        competences_soft=extraire_soft_skills(texte),
        annees_experience_totale=extraire_annees_totale(texte),
        diplomes=extraire_diplomes(texte),
        langues=extraire_langues(texte),
        texte_brut=texte,
    )


def extraire_offre(texte: str) -> OffreExtraite:
    """Pipeline d'extraction complet pour une offre d'emploi."""
    comps = extraire_competences(texte, pour_offre=True)
    print("extraction complete")
    return OffreExtraite(
        titre=extraire_titre_offre(texte),
        competences_requises=[CompetenceOffre(**c) for c in comps],
        annees_experience_requises=extraire_annees_totale(texte),
        type_contrat=extraire_type_contrat(texte),
    )

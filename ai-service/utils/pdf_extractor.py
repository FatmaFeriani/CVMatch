# utils/pdf_extractor.py
import pdfplumber
import io

def extraire_texte_pdf(contenu: bytes) -> str:
    """
    Extrait le texte d'un fichier PDF à partir de son contenu binaire.
    Gère les CV multi-pages et les mises en page complexes (colonnes, tableaux).
    """
    texte_pages = []

    with pdfplumber.open(io.BytesIO(contenu)) as pdf:
        for i, page in enumerate(pdf.pages):
            # Extraction texte brut
            texte = page.extract_text()

            # Si la page a des tableaux (ex: tableau de compétences dans un CV)
            tableaux = page.extract_tables()
            if tableaux:
                for tableau in tableaux:
                    for ligne in tableau:
                        ligne_propre = " | ".join(
                            cellule.strip() if cellule else ""
                            for cellule in ligne
                        )
                        if ligne_propre.strip():
                            texte = (texte or "") + "\n" + ligne_propre

            if texte:
                texte_pages.append(texte.strip())

    return "\n\n".join(texte_pages)


def extraire_texte_depuis_fichier(chemin: str) -> str:
    """
    Extrait le texte d'un PDF à partir d'un chemin fichier (utile pour les tests).
    """
    with open(chemin, "rb") as f:
        return extraire_texte_pdf(f.read())
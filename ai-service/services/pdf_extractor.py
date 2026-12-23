import io
import pdfplumber


def extraire_texte_pdf(contenu: bytes) -> str:
    """
    Extrait le texte brut d'un PDF (bytes).
    Gère les tableaux de compétences et les mises en page multi-colonnes.
    """
    pages = []

    with pdfplumber.open(io.BytesIO(contenu)) as pdf:
        for page in pdf.pages:
            texte = page.extract_text() or ""

            # Récupérer les tableaux (ex: tableau de compétences)
            for tableau in page.extract_tables() or []:
                for ligne in tableau:
                    ligne_propre = " | ".join(
                        cell.strip() if cell else "" for cell in ligne
                    )
                    if ligne_propre.strip():
                        texte += "\n" + ligne_propre

            if texte.strip():
                pages.append(texte.strip())

    return "\n\n".join(pages)
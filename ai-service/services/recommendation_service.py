import re

CATALOGUE_FORMATIONS: dict[str, list[dict]] = {
        # ============================================================
    # DATA SCIENCE / MACHINE LEARNING
    # ============================================================

    "pytorch": [
        {
            "type": "formation",
            "titre": "PyTorch for Deep Learning and Computer Vision",
            "plateforme": "Udemy",
            "duree": "20h",
            "niveau": "intermediaire",
            "objectif": "Maîtriser les tenseurs, l'autograd, les réseaux de neurones et l'entraînement de modèles avec PyTorch"
        },
        {
            "type": "formation",
            "titre": "Practical Deep Learning for Coders",
            "plateforme": "fast.ai",
            "duree": "40h+",
            "niveau": "intermediaire",
            "objectif": "Apprendre le deep learning appliqué avec PyTorch à travers des projets concrets"
        },
        {
            "type": "documentation",
            "titre": "PyTorch Official Tutorials",
            "plateforme": "PyTorch",
            "duree": "10-15h",
            "niveau": "intermediaire",
            "objectif": "Approfondir les concepts PyTorch via les tutoriels officiels (tensors, autograd, nn.Module)"
        },
        {
            "type": "pratique",
            "titre": "Entraîner un modèle de classification d'images",
            "plateforme": "Projet personnel (Kaggle)",
            "duree": "15-25h",
            "niveau": "intermediaire",
            "objectif": "Construire, entraîner et évaluer un réseau de neurones avec PyTorch sur un jeu de données réel"
        },
    ],

    "scikit-learn": [
        {
            "type": "formation",
            "titre": "Machine Learning with Python",
            "plateforme": "Coursera (IBM)",
            "duree": "20h",
            "niveau": "debutant-intermediaire",
            "objectif": "Découvrir les algorithmes de machine learning classiques avec scikit-learn (régression, classification, clustering)"
        },
        {
            "type": "formation",
            "titre": "Supervised Machine Learning: Regression and Classification",
            "plateforme": "Coursera (DeepLearning.AI / Andrew Ng)",
            "duree": "25h",
            "niveau": "intermediaire",
            "objectif": "Comprendre les fondements mathématiques et pratiques du ML supervisé, appliqués avec scikit-learn"
        },
        {
            "type": "documentation",
            "titre": "Scikit-learn Official Tutorials",
            "plateforme": "scikit-learn",
            "duree": "5-10h",
            "niveau": "intermediaire",
            "objectif": "Maîtriser les pipelines, la validation croisée et la sélection de modèles avec scikit-learn"
        },
        {
            "type": "pratique",
            "titre": "Résoudre une compétition Kaggle avec scikit-learn",
            "plateforme": "Kaggle",
            "duree": "15-20h",
            "niveau": "intermediaire",
            "objectif": "Pratiquer le feature engineering, l'entraînement et l'évaluation de modèles sur un cas réel"
        },
    ],

    "tensorflow": [
        {
            "type": "formation",
            "titre": "DeepLearning.AI TensorFlow Developer Professional Certificate",
            "plateforme": "Coursera",
            "duree": "35h",
            "niveau": "intermediaire",
            "objectif": "Construire et entraîner des réseaux de neurones avec TensorFlow et Keras (vision, NLP, séries temporelles)"
        },
        {
            "type": "formation",
            "titre": "Complete TensorFlow 2 and Keras Deep Learning Bootcamp",
            "plateforme": "Udemy",
            "duree": "30h",
            "niveau": "intermediaire",
            "objectif": "Maîtriser TensorFlow 2.x, Keras et les architectures de deep learning courantes"
        },
        {
            "type": "documentation",
            "titre": "TensorFlow Official Tutorials",
            "plateforme": "TensorFlow",
            "duree": "10-15h",
            "niveau": "intermediaire",
            "objectif": "Approfondir TensorFlow via les guides officiels (tf.data, Keras API, entraînement distribué)"
        },
        {
            "type": "certification",
            "titre": "TensorFlow Developer Certificate",
            "plateforme": "TensorFlow / Google",
            "niveau": "avance",
            "objectif": "Valider officiellement ses compétences en développement de modèles TensorFlow"
        },
        {
            "type": "pratique",
            "titre": "Construire un modèle de deep learning de bout en bout",
            "plateforme": "Projet personnel",
            "duree": "15-25h",
            "niveau": "intermediaire",
            "objectif": "Entraîner, évaluer et déployer un modèle TensorFlow sur un cas d'usage concret"
        },
    ],


    # ============================================================
    # BACKEND / ARCHITECTURE (compléments)
    # ============================================================

    "microservices": [
        {
            "type": "formation",
            "titre": "Microservices with Spring Boot and Spring Cloud",
            "plateforme": "Udemy",
            "duree": "20h",
            "niveau": "avance",
            "objectif": "Concevoir des architectures microservices avec Spring Boot, Spring Cloud, Eureka et API Gateway"
        },
        {
            "type": "formation",
            "titre": "Microservices Architecture",
            "plateforme": "Coursera (IBM)",
            "duree": "15h",
            "niveau": "intermediaire",
            "objectif": "Comprendre les principes des microservices : découplage, communication inter-services, résilience"
        },
        {
            "type": "pratique",
            "titre": "Décomposer une application monolithique en microservices",
            "plateforme": "Projet personnel",
            "duree": "20-30h",
            "niveau": "avance",
            "objectif": "Pratiquer la conception de services indépendants, la communication REST/messaging et le déploiement"
        },
    ],

    "hibernate": [
        {
            "type": "formation",
            "titre": "Spring & Hibernate for Beginners (includes JPA)",
            "plateforme": "Udemy",
            "duree": "35h",
            "niveau": "intermediaire",
            "objectif": "Maîtriser l'ORM avec Hibernate/JPA : mapping d'entités, relations, requêtes et transactions"
        },
        {
            "type": "documentation",
            "titre": "Hibernate ORM Official Documentation",
            "plateforme": "Hibernate",
            "duree": "5-10h",
            "niveau": "intermediaire",
            "objectif": "Approfondir la configuration, le cache et l'optimisation des requêtes Hibernate"
        },
        {
            "type": "pratique",
            "titre": "Modéliser une base de données avec JPA/Hibernate",
            "plateforme": "Projet personnel",
            "duree": "15-20h",
            "niveau": "intermediaire",
            "objectif": "Pratiquer le mapping objet-relationnel, les relations OneToMany/ManyToMany et les requêtes JPQL"
        },
    ],

    "maven": [
        {
            "type": "formation",
            "titre": "Apache Maven: Beginner to Guru",
            "plateforme": "Udemy",
            "duree": "8h",
            "niveau": "debutant-intermediaire",
            "objectif": "Maîtriser la gestion de dépendances, le cycle de build et la structure d'un projet Maven"
        },
        {
            "type": "documentation",
            "titre": "Maven Getting Started Guide",
            "plateforme": "Apache Maven",
            "duree": "3-5h",
            "niveau": "debutant",
            "objectif": "Comprendre le POM, les plugins et le cycle de vie Maven"
        },
    ],

    "gradle": [
        {
            "type": "formation",
            "titre": "Gradle for Java Developers",
            "plateforme": "Udemy",
            "duree": "8h",
            "niveau": "intermediaire",
            "objectif": "Maîtriser la configuration Gradle, les tâches personnalisées et la gestion multi-modules"
        },
        {
            "type": "documentation",
            "titre": "Gradle Official Documentation",
            "plateforme": "Gradle",
            "duree": "5h",
            "niveau": "intermediaire",
            "objectif": "Approfondir le build script Gradle et l'intégration avec Spring Boot"
        },
    ],
    # ============================================================
    # PROGRAMMING LANGUAGES
    # ============================================================

    "java": [
        {
            "type": "formation",
            "titre": "Java Programming Masterclass",
            "plateforme": "Udemy",
            "duree": "80h",
            "niveau": "debutant-intermediaire",
            "objectif": "Maîtriser Java, la POO, les collections, les exceptions et les bonnes pratiques"
        },
        {
            "type": "formation",
            "titre": "Java Programming",
            "plateforme": "MOOC.fi",
            "duree": "80h+",
            "niveau": "debutant",
            "objectif": "Apprendre Java progressivement avec de nombreux exercices pratiques"
        },
        {
            "type": "pratique",
            "titre": "Développer une application Java complète",
            "plateforme": "Projet personnel",
            "duree": "20-40h",
            "niveau": "intermediaire",
            "objectif": "Mettre en pratique la POO, les collections, les fichiers et la gestion des erreurs"
        },
        {
            "type": "certification",
            "titre": "Oracle Certified Professional Java SE",
            "plateforme": "Oracle",
            "niveau": "avance",
            "objectif": "Valider officiellement ses compétences Java"
        },
    ],

    "python": [
        {
            "type": "formation",
            "titre": "100 Days of Code - Python",
            "plateforme": "Udemy",
            "duree": "60h+",
            "niveau": "debutant-intermediaire",
            "objectif": "Apprendre Python à travers des exercices et projets progressifs"
        },
        {
            "type": "formation",
            "titre": "Python for Everybody",
            "plateforme": "Coursera",
            "duree": "30h+",
            "niveau": "debutant",
            "objectif": "Acquérir les fondamentaux de Python et de la programmation"
        },
        {
            "type": "formation",
            "titre": "Python for Data Science",
            "plateforme": "Coursera",
            "duree": "20h",
            "niveau": "intermediaire",
            "objectif": "Utiliser Python pour l'analyse et la manipulation de données"
        },
        {
            "type": "pratique",
            "titre": "Créer une application Python complète",
            "plateforme": "Projet personnel",
            "duree": "15-30h",
            "niveau": "intermediaire",
            "objectif": "Construire un projet concret et enrichir son portfolio"
        },
    ],

    "javascript": [
        {
            "type": "formation",
            "titre": "JavaScript - The Complete Guide",
            "plateforme": "Udemy",
            "duree": "50h+",
            "niveau": "debutant-intermediaire",
            "objectif": "Maîtriser JavaScript moderne, ES6+, DOM, asynchrone et API"
        },
        {
            "type": "formation",
            "titre": "JavaScript Algorithms and Data Structures",
            "plateforme": "freeCodeCamp",
            "duree": "30h+",
            "niveau": "intermediaire",
            "objectif": "Renforcer les algorithmes et la résolution de problèmes"
        },
        {
            "type": "pratique",
            "titre": "Construire une application web interactive",
            "plateforme": "Projet personnel",
            "duree": "15-30h",
            "niveau": "intermediaire",
            "objectif": "Mettre JavaScript en pratique dans une application réelle"
        },
    ],

    "typescript": [
        {
            "type": "formation",
            "titre": "Understanding TypeScript",
            "plateforme": "Udemy",
            "duree": "15h",
            "niveau": "intermediaire",
            "objectif": "Maîtriser le typage, interfaces, generics et fonctionnalités avancées"
        },
        {
            "type": "pratique",
            "titre": "Migrer une application JavaScript vers TypeScript",
            "plateforme": "Projet personnel",
            "duree": "10-20h",
            "niveau": "intermediaire",
            "objectif": "Apprendre TypeScript dans un contexte réel"
        },
    ],

    "c++": [
        {
            "type": "formation",
            "titre": "Beginning C++ Programming",
            "plateforme": "Udemy",
            "duree": "46h",
            "niveau": "debutant-intermediaire",
            "objectif": "Maîtriser les fondamentaux du C++ et la programmation orientée objet"
        },
        {
            "type": "pratique",
            "titre": "Résoudre des problèmes algorithmiques en C++",
            "plateforme": "LeetCode / Codeforces",
            "duree": "20h+",
            "niveau": "intermediaire",
            "objectif": "Améliorer les algorithmes et la résolution de problèmes"
        },
    ],


    # ============================================================
    # BACKEND / FRAMEWORKS
    # ============================================================

    "spring boot": [
        {
            "type": "formation",
            "titre": "Spring Boot 3 & Spring Framework 6",
            "plateforme": "Udemy",
            "duree": "30h",
            "niveau": "intermediaire",
            "objectif": "Développer des applications backend modernes avec Spring Boot"
        },
        {
            "type": "formation",
            "titre": "Building RESTful APIs with Spring Boot",
            "plateforme": "Coursera",
            "duree": "15h",
            "niveau": "intermediaire",
            "objectif": "Créer des API REST robustes avec Spring Boot"
        },
        {
            "type": "pratique",
            "titre": "Construire une API REST complète",
            "plateforme": "Projet personnel",
            "duree": "20-30h",
            "niveau": "intermediaire",
            "objectif": "Créer une API avec authentification, CRUD, validation et base de données"
        },
        {
            "type": "pratique",
            "titre": "Développer une architecture Spring Boot en couches",
            "plateforme": "Projet personnel",
            "duree": "15-25h",
            "niveau": "avance",
            "objectif": "Pratiquer Controller, Service, Repository, DTO et gestion des exceptions"
        },
    ],

    "fastapi": [
        {
            "type": "formation",
            "titre": "FastAPI - The Complete Course",
            "plateforme": "Udemy",
            "duree": "10h",
            "niveau": "intermediaire",
            "objectif": "Développer des API modernes avec FastAPI et Python"
        },
        {
            "type": "documentation",
            "titre": "FastAPI Official Tutorial",
            "plateforme": "FastAPI",
            "duree": "5-10h",
            "niveau": "debutant-intermediaire",
            "objectif": "Apprendre FastAPI à partir de la documentation officielle"
        },
        {
            "type": "pratique",
            "titre": "Créer une API REST avec FastAPI et PostgreSQL",
            "plateforme": "Projet personnel",
            "duree": "15-25h",
            "niveau": "intermediaire",
            "objectif": "Combiner API, authentification, base de données et validation"
        },
    ],

    "node.js": [
        {
            "type": "formation",
            "titre": "NodeJS - The Complete Guide",
            "plateforme": "Udemy",
            "duree": "40h",
            "niveau": "intermediaire",
            "objectif": "Développer des applications backend avec Node.js"
        },
        {
            "type": "pratique",
            "titre": "Construire une API REST avec Node.js",
            "plateforme": "Projet personnel",
            "duree": "15-25h",
            "niveau": "intermediaire",
            "objectif": "Créer une API complète avec authentification et base de données"
        },
    ],

    "rest api": [
        {
            "type": "formation",
            "titre": "Building RESTful APIs",
            "plateforme": "Coursera",
            "duree": "10-20h",
            "niveau": "intermediaire",
            "objectif": "Comprendre REST, HTTP, endpoints, statuts et bonnes pratiques"
        },
        {
            "type": "pratique",
            "titre": "Développer une API REST complète",
            "plateforme": "Projet personnel",
            "duree": "15-25h",
            "niveau": "intermediaire",
            "objectif": "Mettre en pratique CRUD, authentification, validation et documentation"
        },
    ],


    # ============================================================
    # FRONTEND
    # ============================================================

    "react": [
        {
            "type": "formation",
            "titre": "React - The Complete Guide",
            "plateforme": "Udemy",
            "duree": "40h",
            "niveau": "intermediaire",
            "objectif": "Maîtriser composants, hooks, state, routing et appels API"
        },
        {
            "type": "documentation",
            "titre": "React Official Documentation",
            "plateforme": "React",
            "duree": "5-10h",
            "niveau": "intermediaire",
            "objectif": "Comprendre les concepts modernes de React"
        },
        {
            "type": "pratique",
            "titre": "Construire une SPA complète avec React",
            "plateforme": "Projet personnel",
            "duree": "20-40h",
            "niveau": "intermediaire",
            "objectif": "Créer une application complète connectée à une API backend"
        },
        {
            "type": "portfolio",
            "titre": "Créer un dashboard professionnel avec React",
            "plateforme": "Projet personnel + GitHub",
            "duree": "15-25h",
            "niveau": "intermediaire",
            "objectif": "Créer un projet présentable dans un portfolio"
        },
    ],

    "html": [
        {
            "type": "formation",
            "titre": "Responsive Web Design",
            "plateforme": "freeCodeCamp",
            "duree": "20h+",
            "niveau": "debutant",
            "objectif": "Maîtriser HTML5 et la structure des applications web"
        },
        {
            "type": "pratique",
            "titre": "Créer une page web responsive",
            "plateforme": "Projet personnel",
            "duree": "5-10h",
            "niveau": "debutant",
            "objectif": "Pratiquer HTML sémantique et responsive design"
        },
    ],

    "css": [
        {
            "type": "formation",
            "titre": "Responsive Web Design",
            "plateforme": "freeCodeCamp",
            "duree": "20h+",
            "niveau": "debutant-intermediaire",
            "objectif": "Maîtriser Flexbox, Grid, responsive design et CSS moderne"
        },
        {
            "type": "pratique",
            "titre": "Reproduire une interface professionnelle",
            "plateforme": "Projet personnel",
            "duree": "10-15h",
            "niveau": "intermediaire",
            "objectif": "Améliorer la maîtrise du layout et du responsive design"
        },
    ],


    # ============================================================
    # DATABASE
    # ============================================================

    "sql": [
        {
            "type": "formation",
            "titre": "SQL for Data Science",
            "plateforme": "Coursera",
            "duree": "15h",
            "niveau": "debutant-intermediaire",
            "objectif": "Maîtriser SELECT, JOIN, GROUP BY, sous-requêtes et agrégations"
        },
        {
            "type": "pratique",
            "titre": "Résoudre des problèmes SQL",
            "plateforme": "HackerRank / LeetCode",
            "duree": "10-20h",
            "niveau": "intermediaire",
            "objectif": "Améliorer la résolution de problèmes SQL"
        },
    ],

    "postgresql": [
        {
            "type": "formation",
            "titre": "SQL and PostgreSQL: The Complete Developer's Guide",
            "plateforme": "Udemy",
            "duree": "22h",
            "niveau": "intermediaire",
            "objectif": "Maîtriser PostgreSQL, SQL et la conception de bases de données"
        },
        {
            "type": "documentation",
            "titre": "PostgreSQL Official Documentation",
            "plateforme": "PostgreSQL",
            "duree": "5-10h",
            "niveau": "intermediaire",
            "objectif": "Approfondir PostgreSQL et ses fonctionnalités avancées"
        },
        {
            "type": "pratique",
            "titre": "Concevoir une base PostgreSQL pour une application",
            "plateforme": "Projet personnel",
            "duree": "10-20h",
            "niveau": "intermediaire",
            "objectif": "Pratiquer modélisation, relations, contraintes et requêtes SQL"
        },
    ],

    "mysql": [
        {
            "type": "formation",
            "titre": "MySQL for Developers",
            "plateforme": "Udemy",
            "duree": "15h",
            "niveau": "intermediaire",
            "objectif": "Maîtriser MySQL et les requêtes SQL"
        },
        {
            "type": "pratique",
            "titre": "Créer une base de données relationnelle complète",
            "plateforme": "Projet personnel",
            "duree": "10-15h",
            "niveau": "intermediaire",
            "objectif": "Pratiquer conception et manipulation d'une base relationnelle"
        },
    ],


    # ============================================================
    # DEVOPS / CLOUD
    # ============================================================

    "docker": [
        {
            "type": "formation",
            "titre": "Docker Mastery",
            "plateforme": "Udemy",
            "duree": "15h",
            "niveau": "intermediaire",
            "objectif": "Maîtriser images, containers, volumes, networks et Docker Compose"
        },
        {
            "type": "documentation",
            "titre": "Docker Get Started",
            "plateforme": "Docker",
            "duree": "5h",
            "niveau": "debutant",
            "objectif": "Comprendre les concepts fondamentaux de Docker"
        },
        {
            "type": "pratique",
            "titre": "Conteneuriser une application complète",
            "plateforme": "Projet personnel",
            "duree": "10-20h",
            "niveau": "intermediaire",
            "objectif": "Dockeriser frontend, backend et base de données"
        },
        {
            "type": "certification",
            "titre": "Docker Certified Associate",
            "plateforme": "Docker",
            "niveau": "avance",
            "objectif": "Valider ses compétences professionnelles Docker"
        },
    ],

    "kubernetes": [
        {
            "type": "formation",
            "titre": "Kubernetes for Developers",
            "plateforme": "Coursera",
            "duree": "20h",
            "niveau": "intermediaire",
            "objectif": "Comprendre pods, deployments, services et configuration Kubernetes"
        },
        {
            "type": "pratique",
            "titre": "Déployer une application sur Kubernetes",
            "plateforme": "Projet personnel",
            "duree": "15-25h",
            "niveau": "intermediaire-avance",
            "objectif": "Pratiquer le déploiement et la gestion d'applications conteneurisées"
        },
        {
            "type": "certification",
            "titre": "CKA - Certified Kubernetes Administrator",
            "plateforme": "CNCF",
            "niveau": "avance",
            "objectif": "Valider officiellement ses compétences Kubernetes"
        },
    ],

    "ci/cd": [
        {
            "type": "formation",
            "titre": "CI/CD with GitHub Actions",
            "plateforme": "GitHub",
            "duree": "5-10h",
            "niveau": "intermediaire",
            "objectif": "Automatiser build, tests et déploiement"
        },
        {
            "type": "pratique",
            "titre": "Créer un pipeline CI/CD complet",
            "plateforme": "GitHub Actions",
            "duree": "10-15h",
            "niveau": "intermediaire",
            "objectif": "Automatiser les tests et le déploiement d'une application"
        },
    ],

    "aws": [
        {
            "type": "formation",
            "titre": "AWS Cloud Practitioner Essentials",
            "plateforme": "AWS",
            "duree": "6h",
            "niveau": "debutant",
            "objectif": "Comprendre les fondamentaux du cloud AWS"
        },
        {
            "type": "formation",
            "titre": "AWS Certified Solutions Architect",
            "plateforme": "Coursera",
            "duree": "40h",
            "niveau": "intermediaire",
            "objectif": "Concevoir des architectures cloud sécurisées et scalables"
        },
        {
            "type": "certification",
            "titre": "AWS Certified Solutions Architect - Associate",
            "plateforme": "AWS",
            "niveau": "intermediaire",
            "objectif": "Valider ses compétences en architecture AWS"
        },
        {
            "type": "pratique",
            "titre": "Déployer une application web sur AWS",
            "plateforme": "AWS",
            "duree": "10-20h",
            "niveau": "intermediaire",
            "objectif": "Acquérir une première expérience pratique du cloud"
        },
    ],


    # ============================================================
    # VERSION CONTROL
    # ============================================================

    "git": [
        {
            "type": "formation",
            "titre": "Git Complete: The definitive guide",
            "plateforme": "Udemy",
            "duree": "6h",
            "niveau": "debutant-intermediaire",
            "objectif": "Maîtriser commits, branches, merge, rebase et workflows"
        },
        {
            "type": "formation",
            "titre": "Git and GitHub",
            "plateforme": "Coursera",
            "duree": "15h",
            "niveau": "debutant",
            "objectif": "Apprendre Git et la collaboration avec GitHub"
        },
        {
            "type": "pratique",
            "titre": "Collaborer sur un projet GitHub",
            "plateforme": "GitHub",
            "duree": "10h+",
            "niveau": "intermediaire",
            "objectif": "Pratiquer branches, pull requests, reviews et résolution de conflits"
        },
    ],

    "github": [
        {
            "type": "formation",
            "titre": "GitHub Skills",
            "plateforme": "GitHub",
            "duree": "5-10h",
            "niveau": "debutant-intermediaire",
            "objectif": "Apprendre GitHub à travers des exercices pratiques"
        },
        {
            "type": "pratique",
            "titre": "Contribuer à un projet open source",
            "plateforme": "GitHub",
            "duree": "10h+",
            "niveau": "intermediaire",
            "objectif": "Acquérir une expérience collaborative réelle"
        },
    ],


    # ============================================================
    # TESTING
    # ============================================================

    "testing": [
        {
            "type": "formation",
            "titre": "Software Testing Fundamentals",
            "plateforme": "Coursera",
            "duree": "15h",
            "niveau": "debutant-intermediaire",
            "objectif": "Comprendre les principes et stratégies de test logiciel"
        },
        {
            "type": "pratique",
            "titre": "Ajouter des tests unitaires à un projet",
            "plateforme": "Projet personnel",
            "duree": "10-15h",
            "niveau": "intermediaire",
            "objectif": "Pratiquer les tests unitaires et l'automatisation"
        },
    ],

    "junit": [
        {
            "type": "formation",
            "titre": "Testing Spring Boot Applications",
            "plateforme": "Udemy",
            "duree": "10h",
            "niveau": "intermediaire",
            "objectif": "Tester efficacement les applications Java et Spring Boot"
        },
        {
            "type": "pratique",
            "titre": "Ajouter une couverture de tests JUnit",
            "plateforme": "Projet personnel",
            "duree": "8-15h",
            "niveau": "intermediaire",
            "objectif": "Écrire des tests unitaires et mesurer la couverture"
        },
    ],


    # ============================================================
    # METHODOLOGIES
    # ============================================================

    "agile": [
        {
            "type": "formation",
            "titre": "Agile Project Management",
            "plateforme": "Coursera",
            "duree": "8h",
            "niveau": "debutant-intermediaire",
            "objectif": "Comprendre les principes Agile et la gestion de projet"
        },
        {
            "type": "certification",
            "titre": "Professional Scrum Master I (PSM I)",
            "plateforme": "Scrum.org",
            "niveau": "intermediaire",
            "objectif": "Valider sa compréhension de Scrum"
        },
        {
            "type": "pratique",
            "titre": "Participer à un projet Agile",
            "plateforme": "Projet personnel / équipe",
            "duree": "20h+",
            "niveau": "intermediaire",
            "objectif": "Pratiquer Scrum, sprints, backlog et rétrospectives"
        },
    ],

    "scrum": [
        {
            "type": "formation",
            "titre": "Introduction to Scrum",
            "plateforme": "Scrum.org",
            "duree": "5h",
            "niveau": "debutant",
            "objectif": "Comprendre les rôles, événements et artefacts Scrum"
        },
        {
            "type": "certification",
            "titre": "Professional Scrum Master I (PSM I)",
            "plateforme": "Scrum.org",
            "niveau": "intermediaire",
            "objectif": "Valider ses connaissances Scrum"
        },
    ],


    # ============================================================
    # ALGORITHMS / COMPUTER SCIENCE
    # ============================================================

    "algorithmes": [
        {
            "type": "formation",
            "titre": "Algorithms and Data Structures",
            "plateforme": "Coursera",
            "duree": "30h+",
            "niveau": "intermediaire",
            "objectif": "Maîtriser structures de données, algorithmes et complexité"
        },
        {
            "type": "pratique",
            "titre": "Résoudre des problèmes algorithmiques",
            "plateforme": "LeetCode / Codeforces",
            "duree": "30h+",
            "niveau": "intermediaire-avance",
            "objectif": "Améliorer la résolution de problèmes techniques"
        },
    ],

    "data structures": [
        {
            "type": "formation",
            "titre": "Data Structures and Algorithms",
            "plateforme": "Coursera",
            "duree": "30h+",
            "niveau": "intermediaire",
            "objectif": "Maîtriser listes, piles, files, arbres, graphes et tables de hachage"
        },
        {
            "type": "pratique",
            "titre": "Résoudre des problèmes de structures de données",
            "plateforme": "LeetCode",
            "duree": "20h+",
            "niveau": "intermediaire",
            "objectif": "Développer la capacité à choisir la bonne structure de données"
        },
    ],
}

DEFAULT_ACTIONS = [
    {"type": "recherche", "titre": "Rechercher des ressources en ligne", "plateforme": "Google / YouTube"},
    {"type": "pratique", "titre": "Pratiquer sur un projet personnel", "plateforme": "GitHub"},
]

NIVEAUX = {"debutant": 1, "intermediaire": 2, "avance": 3, "expert": 4}

def _niveau_score(niveau: str | None) -> int:
    import unicodedata
    if not niveau:
        return 2
    nfd = unicodedata.normalize("NFD", niveau)
    n = "".join(c for c in nfd if unicodedata.category(c) != "Mn").lower().strip()
    return NIVEAUX.get(n, 2)

def _trouver_formations(nom_competence: str) -> list[dict]:
    nom_lower = nom_competence.lower()
    if nom_lower in CATALOGUE_FORMATIONS:
        return CATALOGUE_FORMATIONS[nom_lower]
    # Puis en mot entier : "java" ne correspond pas à "javascript"
    for key in sorted(CATALOGUE_FORMATIONS, key=len, reverse=True):
        if re.search(rf"(?<![\w+#]){re.escape(key)}(?![\w+#])", nom_lower):
            return CATALOGUE_FORMATIONS[key]
    return DEFAULT_ACTIONS

def generer_recommandations(
    detail: list[dict],
    competences_manquantes: list[str],
    comp_offre: list[dict]
) -> list[dict]:
    """
    Génère des recommandations pour :
    1. Les compétences absentes du profil
    2. Les compétences présentes mais avec niveau insuffisant
    """
    recommandations = []

    # Cas 1 — compétences manquantes
    for nom in competences_manquantes:
        comp_o = next((c for c in comp_offre if c.get("nom", "").lower() == nom.lower()), {})
        obligatoire = comp_o.get("obligatoire", True)

        recommandations.append({
            "competence": nom,
            "priorite": "haute" if obligatoire else "moyenne",
            "raison": f"Compétence {'obligatoire' if obligatoire else 'souhaitée'} non détectée dans votre profil",
            "actions": _trouver_formations(nom)
        })

    # Cas 2 — niveau insuffisant
    for item in detail:
        if item.get("matchee") and not item.get("niveau_ok"):
            comp_o = next(
                (c for c in comp_offre if c.get("nom", "").lower() == item["requise"].lower()),
                {}
            )
            niveau_requis = comp_o.get("niveau_requis", "intermediaire")

            recommandations.append({
                "competence": item["matchee"],
                "priorite": "moyenne",
                "raison": f"Niveau insuffisant — niveau {niveau_requis} requis",
                "actions": _trouver_formations(item["matchee"])
            })

    # Trier : haute priorité d'abord
    priorite_ordre = {"haute": 0, "moyenne": 1, "basse": 2}
    recommandations.sort(key=lambda x: priorite_ordre.get(x["priorite"], 2))

    return recommandations
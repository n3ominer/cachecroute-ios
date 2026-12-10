# TP-Maison — dossier de TP

Ce dossier **ne fait pas partie de l'application** (il est en dehors des dossiers synchronisés
`Cachecroute/` et `CachecrouteTests/`, donc rien ici n'est compilé).

```
TP-Maison/
├── SUJET.md          ← commencez ici : l'énoncé, étape par étape (2 h)
├── AIDE-MEMOIRE.md   ← équivalences Kotlin → Swift utiles aujourd'hui
├── A-COPIER/         ← fichiers fournis, à glisser dans le projet au bon moment
│   ├── HouseTests.swift        → CachecrouteTests/        (étape 7 bis)
│   ├── CreateHouseView.swift   → Cachecroute/Features/House/  (étape 9)
│   ├── HouseCreatedView.swift  → Cachecroute/Features/House/  (étape 9)
│   └── JoinHouseView.swift     → Cachecroute/Features/House/  (étape 9)
└── CORRIGE/          ← le corrigé complet. À ouvrir APRÈS avoir essayé.
    ├── House/        (les 7 fichiers de la feature)
    ├── App/          (RootModel, AppDependencies, AppRootView)
    └── Home/         (l'accueil qui affiche le nom et le code)
```

Pour ajouter un fichier au projet : glissez-le dans le dossier voulu du Finder, ou créez-le depuis
Xcode. Le projet utilise des **dossiers synchronisés** : l'ajout à la cible est automatique.

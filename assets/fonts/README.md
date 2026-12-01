# Polices du theme v2

Polices embarquees dans l'application pour s'afficher des le premier lancement, meme hors connexion.
Elles sont declarees dans `pubspec.yaml` et nommees dans `lib/core/theme/app_typography.dart`.

| Famille | Graisses | Usage |
|---|---|---|
| Bricolage Grotesque | 700, 800 | Titres, compteurs |
| Hanken Grotesk | 400, 600, 700 | Texte courant, boutons |
| JetBrains Mono | 400, 600 | Codes de billets, identifiants de stickers |

- **Source :** Google Fonts (fichiers statiques servis par `fonts.gstatic.com`), telecharges le 10 novembre 2026. L'empreinte de chaque fichier a ete verifiee avec celle que reference le paquet `google_fonts` 8.2.0.
- **Licence :** SIL Open Font License 1.1 pour les trois familles (https://openfontlicense.org). Elle autorise l'embarquement dans une application.

Pour ajouter une graisse : telecharger le fichier statique correspondant, l'ajouter ici, puis le declarer dans `pubspec.yaml`.

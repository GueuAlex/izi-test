# Test IziAdmin

Application Android qui vérifie, avant l'événement du 13 décembre, que le téléphone d'un bénévole pourra contrôler les entrées avec IziAdmin.

Elle remplace, sur Android, la page web de test : la page devait demander une autorisation du navigateur pour savoir si le téléphone lit les stickers, et cette fenêtre nommait la technologie. L'application le sait sans rien demander.

## Ce qu'elle teste

1. **Système** : version d'Android (IziAdmin demande Android 8 ou plus récent).
2. **Caméra arrière** : ouverture, résolution, lampe.
3. **Lecture d'un QR code** : le QR code de test des bénévoles, en 45 secondes au plus.
4. **Lecture des stickers** : présente, coupée ou absente, lue sans fenêtre ni autorisation.
5. **Son et vibration** : le son « entrée validée » et la vibration d'IziAdmin.

Le bénévole envoie ensuite son résultat par WhatsApp au numéro de coordination. Si WhatsApp ne s'ouvre pas, le message est copié.

## Lancer

```bash
flutter pub get
flutter run
```

Aucun fichier `.env` : l'application ne contacte aucun serveur.

## Réglages

Tout est dans `lib/core/config/test_config.dart` : date de l'événement, contenu du QR code de test, numéro WhatsApp, délai de lecture, version minimale d'Android.

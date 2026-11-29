# CampusEats Mobile

Application Flutter de précommande avec authentification, menu, panier, créneaux,
commandes, espace cuisine et administration.

Le profil permet de modifier le nom et le téléphone, et d’ajouter ou remplacer
une photo. L’adresse e-mail et le rôle restent en lecture seule.

## Prérequis

- Flutter stable compatible avec Dart 3.11+
- Android SDK et NDK
- API CampusEats accessible

## Installation

```powershell
cd mobile
flutter pub get
```

## Lancement

API locale sur émulateur Android :

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

API locale dans Chrome sous Windows :

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
```

API Render :

```powershell
flutter run --dart-define=API_BASE_URL=https://campuseats-nkv4.onrender.com
```

## Build release

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://campuseats-nkv4.onrender.com
```

Le livrable est créé dans
`build/app/outputs/flutter-apk/app-release.apk`.

## Validation

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --no-pub
```

Le projet contient actuellement 63 tests, incluant l’authentification, le refresh
concurrent-safe, le profil, le panier, le cache du menu, les commandes, les créneaux,
le tableau cuisine et l’administration.

## Notifications FCM

La gestion du token FCM est intégrée. Pour activer les notifications :

1. Créer ou sélectionner le projet Firebase de l’application.
2. Ajouter l’application Android avec l’identifiant configuré dans Gradle.
3. Télécharger `google-services.json`.
4. Placer le fichier dans `mobile/android/app/google-services.json`.
5. Activer les notifications Android 13+ sur l’appareil.
6. Envoyer une notification avec `data.orderId` contenant l’identifiant MongoDB
   de la commande.

Le fichier `google-services.json` ne doit jamais être commité avec des données
sensibles propres à un compte Google.

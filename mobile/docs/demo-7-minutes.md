# Démo CampusEats — 7 minutes

## Préparation

- Deux téléphones ou appareils Android.
- Un compte étudiant, un compte personnel et un compte administrateur.
- Vérifier l’API Render avec `https://campuseats-nkv4.onrender.com/health` juste avant la démo.
- Un menu publié, un créneau disponible et au moins un plat.
- Plan B : APK déjà installée, comptes locaux conservés, captures de secours.

## Minute 0:00–1:00 — Présentation

Présenter le problème : réservations au restaurant universitaire et évitement
des files d’attente. Montrer l’écran d’accueil et expliquer l’architecture
feature-first.

## Minute 1:00–2:30 — Parcours étudiant

1. Se connecter avec le compte étudiant.
2. Ouvrir le menu du jour.
3. Changer de catégorie et ouvrir le détail d’un plat.
4. Ajouter plusieurs plats au panier.
5. Montrer le calcul du total.
6. Quitter puis rouvrir l’application pour montrer la session sécurisée.

## Minute 2:30–4:00 — Réservation

1. Retourner au panier.
2. Choisir un créneau disponible.
3. Confirmer la commande.
4. Montrer le détail et la timeline de statut.
5. Ouvrir l’historique des commandes.

## Minute 4:00–5:00 — Gestion cuisine

Sur le deuxième appareil, se connecter comme personnel.

1. Sélectionner le créneau.
2. Montrer la commande reçue.
3. Passer la commande à « En préparation ».
4. Passer la commande à « Prête ».

Sur le premier appareil, revenir à l’historique et montrer l’état actualisé.

## Minute 5:00–6:00 — Administration

Se connecter comme administrateur.

1. Montrer la gestion des plats.
2. Créer ou modifier un plat.
3. Ouvrir les menus et composer un menu.
4. Montrer les créneaux avec leurs capacités.

## Minute 6:00–7:00 — Sécurité et qualité

Expliquer en une minute :

- Refresh concurrent-safe avec un seul appel après plusieurs 401.
- Gardes de route selon le rôle.
- Erreurs 422 et 409 conservées jusqu’à l’interface.
- Cache puis réseau pour le menu.
- 63 tests Flutter et 18 tests API ; analyse Flutter sans erreur.
- L’APK release a été installée et ouverte sur un téléphone Android 13.
- Le parcours complet FCM reste à valider avec une configuration Firebase
  sûre, sans ajouter de clés au dépôt.

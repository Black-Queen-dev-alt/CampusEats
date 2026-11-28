# Passation — API CampusEats

## État actuel

- L’API Node.js 24+, Express 5, TypeScript et MongoDB est déployée sur Render.
- La PR #6 a été fusionnée dans `main`.
- Le service Render est indiqué **Live** et la connexion à MongoDB a réussi.
- Le contrôle HTTPS `/health` a répondu avec `{"status":"ok", ...}`.
- Le forfait Render gratuit peut mettre le service en veille; la première requête après une période d’inactivité peut prendre une cinquantaine de secondes.
- L’application mobile reste à réaliser; son intégration avec l’API n’a pas encore été testée.

## URL publique

- Base URL : <https://campuseats-nkv4.onrender.com>
- Vérification de santé : <https://campuseats-nkv4.onrender.com/health>

L’URL de santé confirme que le serveur répond, mais ne valide pas à elle seule tous les parcours métier en production.

## Routes principales

| Méthode | Route | Accès / usage |
|---|---|---|
| `POST` | `/auth/register` | Inscription d’un étudiant |
| `POST` | `/auth/login` | Connexion |
| `POST` | `/auth/refresh` | Renouvellement du jeton |
| `POST` | `/auth/logout` | Révocation du jeton de renouvellement |
| `GET`, `PATCH` | `/me` | Profil de l’utilisateur connecté |
| `GET`, `POST`, `PATCH` | `/dishes` | Consultation et gestion des plats |
| `GET`, `POST`, `PATCH` | `/menus` | Consultation et gestion des menus |
| `GET`, `POST`, `PATCH` | `/time-slots` | Consultation et gestion des créneaux |
| `GET`, `POST` | `/orders` | Historique et création des commandes |
| `POST` | `/orders/:id/cancel` | Annulation d’une commande admissible |
| `GET` | `/time-slots/:id/orders` | Commandes d’un créneau, personnel ou admin |
| `PATCH` | `/orders/:id/status` | Mise à jour du statut, personnel ou admin |
| `POST` | `/devices` | Enregistrement d’un jeton FCM |

Les routes protégées utilisent `Authorization: Bearer <accessToken>`. Les autorisations dépendent du rôle et, lorsque requis, de la propriété de la ressource. Les listes sont paginées; `limit` est plafonné à 50.

## Pour commencer le mobile

1. Utiliser `https://campuseats-nkv4.onrender.com` comme base URL de l’API.
2. Envoyer et recevoir les données en JSON.
3. Après connexion, conserver les jetons de manière sécurisée et envoyer l’access token en Bearer pour les routes protégées.
4. Gérer les réponses d’erreur au format `{ "success": false, "error": { "code", "message", "details" } }`.
5. Tester les parcours d’authentification, menus, créneaux, commandes, annulations et autorisations sur l’API déployée.

L’endpoint public `/health` est un contrôle technique, pas un écran de l’application. La base de production peut ne pas contenir de données de démonstration; ne pas supposer que les comptes de développement existent sur Render.

## Développement et documentation

Les instructions complètes, le tableau des routes, les prérequis et les commandes de test sont dans [README.md](./README.md). Les exemples du client REST VS Code sont dans [requests.http](./requests.http); ils ciblent `localhost` par défaut et certains reposent sur des données de développement.

Depuis le dossier `api`, le démarrage local documenté est :

```powershell
Copy-Item .env.example .env
npm ci
npm run seed
npm run dev
```

## Sécurité

- Ne pas transmettre ni committer `.env`, `MONGO_URI`, les secrets JWT ou un mot de passe Atlas.
- Les secrets de production sont configurés dans les variables d’environnement Render; la camarade qui intègre le mobile n’en a pas besoin.
- Des identifiants ont été partagés dans la conversation de déploiement. Avant de diffuser cette passation, vérifier que les identifiants Atlas et JWT exposés ont été remplacés sur Atlas/Render et que le dernier déploiement utilise les nouvelles valeurs.

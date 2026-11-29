---
marp: true
theme: default
size: 16:9
paginate: true
footer: "CampusEats  ·  Soutenance de projet"
title: "CampusEats — Le repas du campus, sans la file d’attente"
description: "Présentation de CampusEats, application mobile de précommande au restaurant universitaire"
---

<style>
:root {
  --ink: #12363a;
  --teal: #087f78;
  --deep: #064e52;
  --orange: #f28a26;
  --muted: #587276;
  --paper: #f5faf8;
  --line: #d7e7e3;
}

section {
  box-sizing: border-box;
  background: linear-gradient(145deg, #fbfdfc 0%, #edf7f4 100%);
  color: var(--ink);
  font-family: "Aptos", "Segoe UI", sans-serif;
  font-size: 22px;
  padding: 48px 62px;
}

h1, h2, h3 { color: var(--deep); letter-spacing: -0.02em; }
h1 { font-size: 48px; margin: 0 0 18px; }
h2 { font-size: 36px; margin: 0 0 24px; }
h3 { font-size: 23px; margin: 0 0 10px; }
p { line-height: 1.35; }
strong { color: var(--teal); }
a { color: var(--teal); }
ul { line-height: 1.42; }
li::marker { color: var(--orange); }

section::after {
  color: var(--muted);
  font-size: 14px;
}

section.cover {
  background: radial-gradient(circle at 84% 15%, #168e82 0%, #08736e 24%, #064e52 72%);
  color: #f7fffc;
  justify-content: center;
}
section.cover h1, section.cover h2, section.cover strong { color: #fff; }
section.cover h1 { font-size: 56px; max-width: 760px; }
section.cover p { color: #d8f1e9; }
section.cover::after { color: #d8f1e9; }
.brand { position: absolute; right: 68px; top: 54px; width: 150px; border-radius: 22px; }
.eyebrow {
  color: var(--teal);
  font-size: 15px;
  font-weight: 700;
  letter-spacing: .12em;
  text-transform: uppercase;
}
.cover .eyebrow { color: #ffbf71; }
.subtitle { font-size: 25px; max-width: 740px; }
.small { color: var(--muted); font-size: 17px; }
.accent { color: var(--orange); }
.grid { display: grid; gap: 18px; }
.grid.two { grid-template-columns: repeat(2, 1fr); }
.grid.three { grid-template-columns: repeat(3, 1fr); }
.grid.four { grid-template-columns: repeat(4, 1fr); }
.card {
  background: rgba(255,255,255,.82);
  border: 1px solid var(--line);
  border-radius: 18px;
  padding: 19px 21px;
  box-shadow: 0 7px 20px rgba(11, 72, 68, .06);
}
.card p { font-size: 18px; margin: 7px 0 0; }
.card h3 { color: var(--teal); }
.number { color: var(--orange); font-size: 30px; font-weight: 800; }
.pill {
  border: 1px solid #a9d8d0;
  border-radius: 999px;
  color: var(--deep);
  display: inline-block;
  font-size: 15px;
  font-weight: 700;
  margin: 4px 5px 4px 0;
  padding: 5px 12px;
}
.flow { align-items: stretch; display: flex; gap: 12px; }
.flow .card { flex: 1; }
.arrow { align-self: center; color: var(--orange); font-size: 30px; font-weight: 800; }
.quote {
  border-left: 5px solid var(--orange);
  color: var(--deep);
  font-size: 28px;
  font-weight: 700;
  line-height: 1.3;
  margin: 28px 0;
  padding: 8px 0 8px 22px;
}
.architecture { align-items: center; display: flex; gap: 14px; margin: 20px 0; }
.architecture .node {
  background: #fff;
  border: 1px solid var(--line);
  border-radius: 16px;
  flex: 1;
  min-height: 125px;
  padding: 17px;
  text-align: center;
}
.architecture .node b { color: var(--teal); display: block; font-size: 21px; margin-bottom: 8px; }
.architecture .node span { color: var(--muted); font-size: 16px; }
.architecture .arrow { font-size: 25px; }
.dark-panel {
  background: var(--deep);
  border-radius: 18px;
  color: #f2fffb;
  padding: 20px 24px;
}
.dark-panel h3, .dark-panel strong { color: #ffbf71; }
.dark-panel p { margin: 5px 0; }
.center { text-align: center; }
.closing {
  background: linear-gradient(145deg, #064e52, #087f78);
  color: #f7fffc;
  justify-content: center;
  text-align: center;
}
.closing h1, .closing h2, .closing strong { color: #fff; }
.closing p { color: #d8f1e9; }
</style>

<!-- _class: cover -->

![CampusEats](../mobile/assets/images/logo.png)

<div class="eyebrow">Soutenance de projet · 2026</div>

# Le repas du campus,<br>sans la file d’attente.

<p class="subtitle">CampusEats — l’application mobile de précommande et de retrait au restaurant universitaire.</p>

<p>Une commande. Un créneau. Un retrait mieux organisé.</p>

<!--
00:30 — Accroche : CampusEats permet à l’étudiant de préparer son repas avant d’arriver au restaurant et à l’équipe de traiter les commandes par créneau.
-->

---

<div class="eyebrow">01 · Le besoin</div>

## À l’heure du déjeuner, chaque minute compte.

<div class="grid three">
  <div class="card">
    <div class="number">01</div>
    <h3>Attente concentrée</h3>
    <p>Les arrivées se regroupent sur une courte période et créent des files au service.</p>
  </div>
  <div class="card">
    <div class="number">02</div>
    <h3>Peu de visibilité</h3>
    <p>L’étudiant découvre tardivement les plats disponibles et le temps nécessaire.</p>
  </div>
  <div class="card">
    <div class="number">03</div>
    <h3>Coordination manuelle</h3>
    <p>La cuisine doit repérer les commandes, les prioriser et suivre leur préparation.</p>
  </div>
</div>

<div class="quote">Comment réserver son repas à l’avance et rendre le retrait plus prévisible&nbsp;?</div>

<!--
01:00 — Présenter le problème comme une hypothèse produit, sans prétendre avoir mesuré une réduction de file. L’objectif du projet est de structurer la réservation et le retrait.
-->

---

<div class="eyebrow">02 · La proposition</div>

## Un parcours simple, de la découverte au retrait.

<div class="flow">
  <div class="card center"><div class="number">1</div><h3>Découvrir</h3><p>Menu du jour et détails des plats</p></div>
  <div class="arrow">›</div>
  <div class="card center"><div class="number">2</div><h3>Composer</h3><p>Panier et total calculé</p></div>
  <div class="arrow">›</div>
  <div class="card center"><div class="number">3</div><h3>Réserver</h3><p>Choix d’un créneau disponible</p></div>
  <div class="arrow">›</div>
  <div class="card center"><div class="number">4</div><h3>Retirer</h3><p>Suivi de l’avancement</p></div>
</div>

<p class="small center">Une expérience mobile connectée à une API commune aux espaces étudiant, cuisine et administration.</p>

<!--
01:15 — Faire le lien entre le problème et la réponse : l’application n’est pas seulement une carte de menu, elle coordonne une réservation et son traitement.
-->

---

<div class="eyebrow">03 · Les utilisateurs</div>

## Trois rôles, une même chaîne de service.

<div class="grid three">
  <div class="card">
    <h3>Étudiant</h3>
    <p>Consulte le menu, choisit ses plats, réserve un créneau et suit sa commande.</p>
    <span class="pill">Menu</span><span class="pill">Panier</span><span class="pill">Historique</span>
  </div>
  <div class="card">
    <h3>Personnel</h3>
    <p>Affiche les commandes du créneau choisi et fait avancer leur statut en cuisine.</p>
    <span class="pill">Commandes</span><span class="pill">Préparation</span><span class="pill">Retrait</span>
  </div>
  <div class="card">
    <h3>Administrateur</h3>
    <p>Gère les plats, les menus, les créneaux, le personnel et la synthèse d’activité.</p>
    <span class="pill">Catalogue</span><span class="pill">Menus</span><span class="pill">Gestion</span>
  </div>
</div>

<div class="dark-panel">
  <p><strong>Principe :</strong> chaque espace expose les actions utiles à son rôle; l’API contrôle aussi les autorisations côté serveur.</p>
</div>

<!--
01:15 — Expliquer brièvement la séparation des responsabilités et pourquoi les rôles sont contrôlés par l’API, pas seulement cachés dans l’interface.
-->

---

<div class="eyebrow">04 · Parcours opérationnel</div>

## La commande reste suivie jusqu’au comptoir.

<div class="grid two">
  <div class="card">
    <h3>Du côté étudiant</h3>
    <ol>
      <li>Choisir les plats du menu publié.</li>
      <li>Vérifier le panier et le total.</li>
      <li>Sélectionner un créneau de retrait.</li>
      <li>Consulter l’état de la commande.</li>
    </ol>
  </div>
  <div class="card">
    <h3>Du côté cuisine</h3>
    <ol>
      <li>Ouvrir la date et le créneau concernés.</li>
      <li>Voir les commandes reçues.</li>
      <li>Passer à « en préparation », puis « prête ».</li>
      <li>Confirmer le retrait au bon moment.</li>
    </ol>
  </div>
</div>

<p class="small">Le créneau sélectionné est la référence commune entre la réservation de l’étudiant et la liste de travail en cuisine.</p>

<!--
01:15 — Insister sur le lien entre le créneau choisi à la commande et celui filtré dans l’espace cuisine. Le personnel peut actualiser la liste au besoin.
-->

---

<div class="eyebrow">05 · Architecture</div>

## Une application mobile, une API, des services dédiés.

<div class="architecture">
  <div class="node"><b>Application Flutter</b><span>Android · Web<br>Espaces par rôle</span></div>
  <div class="arrow">⇄</div>
  <div class="node"><b>API REST</b><span>Node.js 24 · Express 5<br>TypeScript · HTTPS</span></div>
  <div class="arrow">⇄</div>
  <div class="node"><b>MongoDB Atlas</b><span>Comptes · Menus<br>Créneaux · Commandes</span></div>
</div>

<div class="grid two">
  <div class="card">
    <h3>Images</h3>
    <p>Les photos de plats passent par Cloudinary; l’API stocke l’URL retournée.</p>
  </div>
  <div class="card">
    <h3>Notifications</h3>
    <p>L’intégration des jetons FCM est présente; l’envoi réel reste à valider avec Firebase configuré côté serveur et Android.</p>
  </div>
</div>

<p class="small">API en ligne : <strong>campuseats-nkv4.onrender.com</strong></p>

<!--
01:30 — Décrire le chemin d’une requête. Mentionner que les identifiants sont fournis par configuration d’environnement et ne sont pas inclus dans le dépôt.
-->

---

<div class="eyebrow">06 · Règles métier</div>

## Réserver sans dépasser la capacité.

<div class="grid two">
  <div class="card">
    <h3>Contrôles à la commande</h3>
    <ul>
      <li>Le menu doit être disponible pour la date.</li>
      <li>Le créneau doit exister et avoir de la capacité.</li>
      <li>Le stock journalier du plat est vérifié.</li>
      <li>Le serveur calcule le montant et conserve un instantané des plats.</li>
    </ul>
  </div>
  <div class="card">
    <h3>Réservation cohérente</h3>
    <ul>
      <li>Capacité du créneau réservée atomiquement.</li>
      <li>Stock du menu réservé avec la commande.</li>
      <li>Conflit métier renvoyé si une ressource est épuisée.</li>
      <li>Une annulation admissible libère les réservations.</li>
    </ul>
  </div>
</div>

<div class="dark-panel">
  <p><strong>Résultat attendu :</strong> deux demandes concurrentes ne doivent pas faire accepter des commandes au-delà des limites configurées.</p>
</div>

<!--
01:15 — C’est le cœur métier à mettre en valeur : la disponibilité est validée au moment où la commande est créée, et non uniquement à l’affichage du menu.
-->

---

<div class="eyebrow">07 · Gestion &amp; pilotage</div>

## L’administration pilote le service au même endroit.

<div class="grid four">
  <div class="card"><h3>Plats</h3><p>Catalogue, prix, disponibilité et photo.</p></div>
  <div class="card"><h3>Menus</h3><p>Composition et publication par date.</p></div>
  <div class="card"><h3>Créneaux</h3><p>Horaires et capacité de retrait.</p></div>
  <div class="card"><h3>Personnel</h3><p>Gestion des comptes et des rôles.</p></div>
</div>

<div class="quote">Le tableau de bord rassemble les indicateurs utiles pour lire l’activité.</div>

<p class="small">Les métriques proviennent de l’API; le tableau de bord se rafraîchit à l’ouverture ou à la demande.</p>

<!--
01:15 — Montrer que l’administration couvre le cycle opérationnel. Préciser que le tableau de bord ne prétend pas être un flux temps réel permanent.
-->

---

<div class="eyebrow">08 · Sécurité &amp; qualité</div>

## Les règles sont appliquées aussi côté serveur.

<div class="grid two">
  <div class="card">
    <h3>Protection des accès</h3>
    <ul>
      <li>Mots de passe hachés avec Argon2.</li>
      <li>Jetons d’accès JWT et renouvellement rotatif.</li>
      <li>Contrôle des rôles et de la propriété des commandes.</li>
      <li>Validation des entrées avec Zod.</li>
    </ul>
  </div>
  <div class="card">
    <h3>Vérifications automatisées</h3>
    <ul>
      <li><strong>63 tests Flutter</strong> passés.</li>
      <li><strong>18 tests API</strong> passés.</li>
      <li>Vérification TypeScript de l’API réussie.</li>
      <li>Tests ciblés sur authentification, commandes et concurrence.</li>
    </ul>
  </div>
</div>

<p class="small">Résultats de la suite vérifiés le 29 novembre 2026.</p>

<!--
01:00 — Présenter des éléments vérifiables plutôt que promettre une sécurité absolue. Les suites testent des parcours clés, sans remplacer un audit ni un pilote réel.
-->

---

<div class="eyebrow">09 · Démonstration</div>

## Un scénario court pour voir le système en action.

<div class="flow">
  <div class="card center"><h3>Étudiant</h3><p>Choisir un plat<br>et un créneau</p></div>
  <div class="arrow">›</div>
  <div class="card center"><h3>Personnel</h3><p>Retrouver la commande<br>et la préparer</p></div>
  <div class="arrow">›</div>
  <div class="card center"><h3>Étudiant</h3><p>Vérifier le statut<br>actualisé</p></div>
</div>

<div class="grid two">
  <div class="card">
    <h3>Plan de démonstration</h3>
    <p>Utiliser un menu publié, un créneau futur disponible et des comptes de démonstration préparés à l’avance.</p>
  </div>
  <div class="card">
    <h3>Plan de secours</h3>
    <p>Préparer des captures d’écran et vérifier l’API avant la soutenance; l’hébergement gratuit peut se mettre en veille.</p>
  </div>
</div>

<!--
01:30 — Faire une démonstration de bout en bout si le temps et la connexion le permettent. Préparer les comptes et les données avant la présentation; ne pas afficher de secrets ni de mots de passe dans les slides.
-->

---

<div class="eyebrow">10 · Équipe &amp; collaboration</div>

## Quatre responsabilités principales, un travail collectif.

<div class="grid four">
  <div class="card"><h3>Bougma Sadiata</h3><p>Responsabilité principale : API.</p></div>
  <div class="card"><h3>Congo Anifatou</h3><p>Responsabilité principale : application mobile.</p></div>
  <div class="card"><h3>Kabore Océane</h3><p>Responsabilité principale : design.</p></div>
  <div class="card"><h3>Compaore Salamata (Sali)</h3><p>Responsabilité principale : tests et autres tâches du projet.</p></div>
</div>

<p class="small">Ces rôles ne sont pas exclusifs : les quatre membres ont travaillé dans chacune des quatre parties, partagé les changements avec Git et tenu des réunions pour certaines décisions.</p>

---

<div class="eyebrow">11 · État du projet</div>

## Un socle fonctionnel, des évolutions identifiées.

<div class="grid two">
  <div class="card">
    <h3>Déjà en place</h3>
    <ul>
      <li>Application Flutter et API REST déployée.</li>
      <li>Parcours étudiant, cuisine et administration.</li>
      <li>Gestion des plats, menus, commandes et créneaux.</li>
      <li>Tests automatisés et documentation d’API.</li>
    </ul>
  </div>
  <div class="card">
    <h3>Prochaines étapes</h3>
    <ul>
      <li>Valider le parcours avec des utilisateurs sur site.</li>
      <li>Valider l’envoi des notifications sur des appareils configurés.</li>
      <li>Suivre les erreurs et la disponibilité en production.</li>
      <li>Améliorer les indicateurs avec les retours du restaurant.</li>
    </ul>
  </div>
</div>

<p class="small">Le parcours FCM complet reste à vérifier avec la configuration Firebase côté serveur et Android.</p>

<!--
01:30 — Distinguer ce qui est livré de ce qui reste à configurer ou à valider en conditions réelles. Cela donne une conclusion crédible et ouvre sur des perspectives concrètes.
-->

---

<!-- _class: closing -->

<div class="eyebrow">CampusEats</div>

# Commander avant.<br>Retirer au bon moment.

<p class="subtitle">Une expérience plus claire pour l’étudiant,<br>un flux de commandes mieux organisé pour l’équipe.</p>

<h2>Merci. · Questions&nbsp;?</h2>

<p class="small">API : https://campuseats-nkv4.onrender.com/health</p>

<!--
01:00 — Résumer la valeur en une phrase, remercier le jury et laisser place aux questions.
-->

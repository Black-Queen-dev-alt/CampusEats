---
marp: true
theme: default
size: 16:9
paginate: true
footer: "CampusEats  ·  Project Presentation"
title: "CampusEats — Campus meals, without the queue"
description: "CampusEats mobile pre-ordering and pickup management for university dining"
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

<div class="eyebrow">CampusEats · Project presentation · 2026</div>

# Campus meals,<br>without the queue.

<p class="subtitle">A mobile pre-ordering and pickup app for university dining.</p>

<p>Order ahead. Choose a pickup slot. Collect with confidence.</p>

---

<div class="eyebrow">01 · The need</div>

## At lunchtime, every minute matters.

<div class="grid three">
  <div class="card">
    <div class="number">01</div>
    <h3>Peak-time queues</h3>
    <p>Lunch arrivals cluster into a short window, putting pressure on the serving line.</p>
  </div>
  <div class="card">
    <div class="number">02</div>
    <h3>Limited visibility</h3>
    <p>Students may not know which meals are available or how long pickup will take.</p>
  </div>
  <div class="card">
    <div class="number">03</div>
    <h3>Manual coordination</h3>
    <p>Kitchen staff need a clear way to find, prioritize, and track incoming orders.</p>
  </div>
</div>

<div class="quote">How can students order ahead and make pickup more predictable?</div>

---

<div class="eyebrow">02 · The solution</div>

## One simple journey, from menu to pickup.

<div class="flow">
  <div class="card center"><div class="number">1</div><h3>Discover</h3><p>Daily menu and dish details</p></div>
  <div class="arrow">›</div>
  <div class="card center"><div class="number">2</div><h3>Build</h3><p>Cart and clear total</p></div>
  <div class="arrow">›</div>
  <div class="card center"><div class="number">3</div><h3>Reserve</h3><p>Choose an available pickup slot</p></div>
  <div class="arrow">›</div>
  <div class="card center"><div class="number">4</div><h3>Collect</h3><p>Track order progress</p></div>
</div>

<p class="small center">One mobile experience connects student, kitchen, and administration workflows.</p>

---

<div class="eyebrow">03 · Users</div>

## Three roles. One connected service.

<div class="grid three">
  <div class="card">
    <h3>Student</h3>
    <p>Browses the menu, selects dishes, books a pickup slot, and tracks the order.</p>
    <span class="pill">Menu</span><span class="pill">Cart</span><span class="pill">Orders</span>
  </div>
  <div class="card">
    <h3>Staff</h3>
    <p>Views orders for a selected slot and updates their progress in the kitchen.</p>
    <span class="pill">Orders</span><span class="pill">Preparation</span><span class="pill">Pickup</span>
  </div>
  <div class="card">
    <h3>Administrator</h3>
    <p>Manages dishes, menus, pickup slots, staff, and an activity summary.</p>
    <span class="pill">Catalog</span><span class="pill">Menus</span><span class="pill">Management</span>
  </div>
</div>

<div class="dark-panel">
  <p><strong>Design principle:</strong> each role sees the actions it needs, while the API enforces permissions on the server.</p>
</div>

---

<div class="eyebrow">04 · Order workflow</div>

## Every order is tracked through pickup.

<div class="grid two">
  <div class="card">
    <h3>Student journey</h3>
    <ol>
      <li>Choose dishes from the published menu.</li>
      <li>Review the cart and total.</li>
      <li>Select a pickup slot.</li>
      <li>Check the order status.</li>
    </ol>
  </div>
  <div class="card">
    <h3>Kitchen workflow</h3>
    <ol>
      <li>Select the relevant date and pickup slot.</li>
      <li>View orders for that slot.</li>
      <li>Move each order to “preparing” and then “ready”.</li>
      <li>Confirm pickup when the order is collected.</li>
    </ol>
  </div>
</div>

<p class="small">The selected slot links the student’s reservation to the kitchen’s work queue.</p>

---

<div class="eyebrow">05 · Architecture</div>

## A mobile app, one API, and dedicated services.

<div class="architecture">
  <div class="node"><b>Flutter app</b><span>Android · Web<br>Role-based spaces</span></div>
  <div class="arrow">⇄</div>
  <div class="node"><b>REST API</b><span>Node.js 24 · Express 5<br>TypeScript · HTTPS</span></div>
  <div class="arrow">⇄</div>
  <div class="node"><b>MongoDB Atlas</b><span>Accounts · Menus<br>Slots · Orders</span></div>
</div>

<div class="grid two">
  <div class="card">
    <h3>Dish images</h3>
    <p>Images are uploaded to Cloudinary; the API stores the returned URL.</p>
  </div>
  <div class="card">
    <h3>Notifications</h3>
    <p>FCM token support is integrated; sending push notifications requires Firebase configuration.</p>
  </div>
</div>

<p class="small">Live API: <strong>campuseats-nkv4.onrender.com</strong></p>

---

<div class="eyebrow">06 · Business rules</div>

## Reserve without exceeding capacity.

<div class="grid two">
  <div class="card">
    <h3>Order checks</h3>
    <ul>
      <li>The menu must be available for the selected date.</li>
      <li>The pickup slot must exist and have capacity.</li>
      <li>Daily dish stock is checked.</li>
      <li>The server calculates the total and saves a snapshot of ordered dishes.</li>
    </ul>
  </div>
  <div class="card">
    <h3>Consistent reservation</h3>
    <ul>
      <li>Slot capacity is reserved atomically.</li>
      <li>Menu stock is reserved with the order.</li>
      <li>A business conflict is returned when a resource is exhausted.</li>
      <li>Eligible cancellations release reservations.</li>
    </ul>
  </div>
</div>

<div class="dark-panel">
  <p><strong>Expected outcome:</strong> concurrent requests cannot push accepted orders beyond configured limits.</p>
</div>

---

<div class="eyebrow">07 · Operations &amp; oversight</div>

## Administration brings service management together.

<div class="grid four">
  <div class="card"><h3>Dishes</h3><p>Catalog, prices, availability, and photos.</p></div>
  <div class="card"><h3>Menus</h3><p>Daily composition and publication.</p></div>
  <div class="card"><h3>Pickup slots</h3><p>Times and capacity.</p></div>
  <div class="card"><h3>Staff</h3><p>Account and role management.</p></div>
</div>

<div class="quote">The dashboard brings key activity indicators into one view.</div>

<p class="small">Metrics come from the API; the dashboard refreshes when opened or on request.</p>

---

<div class="eyebrow">08 · Security &amp; quality</div>

## Access rules are enforced on the server.

<div class="grid two">
  <div class="card">
    <h3>Access protection</h3>
    <ul>
      <li>Passwords hashed with Argon2.</li>
      <li>JWT access tokens with rotating refresh tokens.</li>
      <li>Role checks and order ownership validation.</li>
      <li>Input validation with Zod.</li>
    </ul>
  </div>
  <div class="card">
    <h3>Automated checks</h3>
    <ul>
      <li><strong>63 Flutter tests</strong> passed.</li>
      <li><strong>18 API tests</strong> passed.</li>
      <li>API TypeScript validation passed.</li>
      <li>Focused tests cover authentication, orders, and concurrency.</li>
    </ul>
  </div>
</div>

<p class="small">Test results verified on November 29, 2026.</p>

---

<div class="eyebrow">09 · Product demo</div>

## A short end-to-end scenario.

<div class="flow">
  <div class="card center"><h3>Student</h3><p>Choose a dish<br>and pickup slot</p></div>
  <div class="arrow">›</div>
  <div class="card center"><h3>Staff</h3><p>Find the order<br>and prepare it</p></div>
  <div class="arrow">›</div>
  <div class="card center"><h3>Student</h3><p>Check the<br>updated status</p></div>
</div>

<div class="grid two">
  <div class="card">
    <h3>Demo setup</h3>
    <p>Prepare a published menu, an available future slot, and test accounts in advance.</p>
  </div>
  <div class="card">
    <h3>Backup plan</h3>
    <p>Keep screenshots ready and check the API beforehand; the free hosting plan may sleep when idle.</p>
  </div>
</div>

---

<div class="eyebrow">10 · Team &amp; collaboration</div>

## Four primary responsibilities. One shared effort.

<div class="grid four">
  <div class="card"><h3>Bougma Sadiata</h3><p>Primary responsibility: API.</p></div>
  <div class="card"><h3>Congo Anifatou</h3><p>Primary responsibility: mobile app.</p></div>
  <div class="card"><h3>Kabore Océane</h3><p>Primary responsibility: design.</p></div>
  <div class="card"><h3>Compaore Salamata (Sali)</h3><p>Primary responsibility: tests and other project tasks.</p></div>
</div>

<p class="small">These roles were not exclusive: all four members worked across all four areas, shared changes through Git, and held meetings to make some project decisions.</p>

---

<div class="eyebrow">11 · Project status</div>

## A working foundation, with clear next steps.

<div class="grid two">
  <div class="card">
    <h3>Delivered</h3>
    <ul>
      <li>Flutter app and deployed REST API.</li>
      <li>Student, kitchen, and administration workflows.</li>
      <li>Dish, menu, order, and pickup-slot management.</li>
      <li>Automated tests and API documentation.</li>
    </ul>
  </div>
  <div class="card">
    <h3>Next steps</h3>
    <ul>
      <li>Validate the workflow with on-site users.</li>
      <li>Validate push delivery on configured devices.</li>
      <li>Monitor production errors and availability.</li>
      <li>Refine dashboard metrics using restaurant feedback.</li>
    </ul>
  </div>
</div>

<p class="small">The full FCM flow still needs validation with Firebase configured on the server and Android app.</p>

---

<!-- _class: closing -->

<div class="eyebrow">CampusEats</div>

# Order ahead.<br>Pick up on time.

<p class="subtitle">A clearer experience for students.<br>A better-organized workflow for staff.</p>

<h2>Thank you. · Questions?</h2>

<p class="small">API health: https://campuseats-nkv4.onrender.com/health</p>

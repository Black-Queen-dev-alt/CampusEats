import mongoose from 'mongoose';
import { env } from '../config/env';
import { hashPassword } from '../common/utils/hash';
import { User } from '../modules/users/user.model';
import { Dish } from '../modules/dishes/dish.model';
import { Menu } from '../modules/menus/menu.model';

function getFormattedDate(offsetDays = 0): string {
  const d = new Date();
  d.setUTCDate(d.getUTCDate() + offsetDays);
  return d.toISOString().split('T')[0];
}

async function seedDatabase(): Promise<void> {
  console.log('ðŸŒ± DÃ©marrage du script de peuplement (Seed CampusEats - DÃ©veloppeur 2)...');
  console.log('ðŸ”Œ Connexion Ã  MongoDB...');

  await mongoose.connect(env.MONGO_URI);

  // Les comptes de dÃ©monstration ne remplacent ni ne suppriment les donnÃ©es existantes.
  console.log('ðŸ‘¤ VÃ©rification des comptes de dÃ©monstration (Argon2id)...');
  const [adminPassword, staffPassword, studentPassword] = await Promise.all([
    hashPassword('Admin1234!'),
    hashPassword('Staff1234!'),
    hashPassword('Student1234!'),
  ]);

  const demoUsers = [
    {
      email: 'admin@campuseats.univ.edu',
      password: adminPassword,
      fullName: 'Dr Lebian NIKIEMA (Admin)',
      role: 'admin',
      status: 'actif',
      phone: '+226 71 82 56 66',
    },
    {
      email: 'staff@campuseats.univ.edu',
      password: staffPassword,
      fullName: 'Chef Amadou (Personnel Cuisine)',
      role: 'personnel',
      status: 'actif',
      phone: '+226 70 00 00 01',
    },
    {
      email: 'student@campuseats.univ.edu',
      password: studentPassword,
      fullName: 'Grace Oceane (Ã‰tudiante)',
      role: 'etudiant',
      status: 'actif',
      phone: '+226 70 00 00 02',
    },
    {
      email: 'student2@campuseats.univ.edu',
      password: studentPassword,
      fullName: 'Moussa TraorÃ© (Ã‰tudiant)',
      role: 'etudiant',
      status: 'actif',
      phone: '+226 70 00 00 03',
    },
  ];
  await Promise.all(
    demoUsers.map((user) =>
      User.updateOne(
        { email: user.email },
        { $setOnInsert: user },
        { upsert: true, runValidators: true },
      ),
    ),
  );

  // 3. CrÃ©ation du Catalogue de Plats (11 plats variÃ©s avec allergÃ¨nes & prix entiers en centimes - RG09)
  console.log('ðŸ² CrÃ©ation du catalogue de plats du restaurant universitaire...');
  const dishSeeds = [
    // EntrÃ©es
    {
      name: 'Salade FraÃ®cheur MaraÃ®chÃ¨re',
      description: 'Jeunes pousses, tomates cerises, concombres et vinaigrette aux agrumes.',
      priceInFcfa: 450, // 4.50 â‚¬ ou 450 FCFA
      category: 'entree',
      allergens: [],
      isVegetarian: true,
      photoUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=500',
      isActive: true,
    },
    {
      name: 'VeloutÃ© de Potimarron & CroÃ»tons',
      description: 'CrÃ¨me onctueuse de potimarron rÃ´ti avec graines de courge et croÃ»tons.',
      priceInFcfa: 350,
      category: 'entree',
      allergens: ['gluten', 'lactose'],
      isVegetarian: true,
      photoUrl: 'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=500',
      isActive: true,
    },
    // Plats principaux
    {
      name: 'Riz au Gras Royal & Poulet BraisÃ©',
      description: 'Riz mijotÃ© aux petits lÃ©gumes parfumÃ©s et cuisse de poulet braisÃ©e aux Ã©pices locales.',
      priceInFcfa: 1500, // 15.00 â‚¬ ou 1500 FCFA
      category: 'plat',
      allergens: ['celeri'],
      isVegetarian: false,
      photoUrl: 'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?w=500',
      isActive: true,
    },
    {
      name: 'MafÃ© Traditionnel au BÅ“uf Tendre',
      description: 'RagoÃ»t savoureux Ã  la pÃ¢te d\'arachide, patates douces et riz blanc parfumÃ©.',
      priceInFcfa: 1600,
      category: 'plat',
      allergens: ['arachides'],
      isVegetarian: false,
      photoUrl: 'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=500',
      isActive: true,
    },
    {
      name: 'Spaghetti Bolognaise Maison',
      description: 'PÃ¢tes fraÃ®ches, sauce mijotÃ©e pur bÅ“uf et coulis de tomates au basilic.',
      priceInFcfa: 1300,
      category: 'plat',
      allergens: ['gluten', 'lactose', 'oeufs'],
      isVegetarian: false,
      photoUrl: 'https://images.unsplash.com/photo-1621996346565-e3d5d62810a9?w=500',
      isActive: true,
    },
    {
      name: 'Wok VÃ©gÃ©tarien Tofu Croustillant & Quinoa',
      description: 'Tofu marinÃ© au soja, lÃ©gumes croquants et graines de sÃ©same grillÃ©es.',
      priceInFcfa: 1200,
      category: 'plat',
      allergens: ['soja', 'sesame'],
      isVegetarian: true,
      photoUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=500',
      isActive: true,
    },
    {
      name: 'PavÃ© de Saumon GrillÃ© & Riz Basmati',
      description: 'Saumon Atlantique grillÃ© Ã  la plancha avec Ã©mulsion citronnÃ©e Ã  l\'aneth.',
      priceInFcfa: 1800,
      category: 'plat',
      allergens: ['poisson', 'lactose'],
      isVegetarian: false,
      photoUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?w=500',
      isActive: true,
    },
    // Desserts
    {
      name: 'Fondant au Chocolat CÅ“ur Coulant',
      description: 'Chocolat noir intense 70% et Ã©clats de noisettes torrÃ©fiÃ©es.',
      priceInFcfa: 400,
      category: 'dessert',
      allergens: ['gluten', 'lactose', 'oeufs'],
      isVegetarian: true,
      photoUrl: 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=500',
      isActive: true,
    },
    {
      name: 'Coupe de Fruits Exotiques Frais',
      description: 'Ananas Victoria, mangue fraÃ®che et fruits de la passion.',
      priceInFcfa: 300,
      category: 'dessert',
      allergens: [],
      isVegetarian: true,
      photoUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500',
      isActive: true,
    },
    // Boissons
    {
      name: 'Jus Artisanal Bissap & Menthe (33cl)',
      description: 'Infusion de fleurs d\'hibiscus, menthe poivrÃ©e et vanille.',
      priceInFcfa: 250,
      category: 'boisson',
      allergens: [],
      isVegetarian: true,
      photoUrl: 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?w=500',
      isActive: true,
    },
    {
      name: 'Eau MinÃ©rale Naturelle Pure (50cl)',
      description: 'Bouteille d\'eau minÃ©rale plate fraÃ®che.',
      priceInFcfa: 100,
      category: 'boisson',
      allergens: [],
      isVegetarian: true,
      photoUrl: 'https://images.unsplash.com/photo-1548839140-29a749e1bc4e?w=500',
      isActive: true,
    },
  ];
  const dishes = await Promise.all(
    dishSeeds.map((dish) =>
      Dish.findOneAndUpdate(
        { name: dish.name },
        { $setOnInsert: dish },
        { upsert: true, new: true, runValidators: true },
      ),
    ),
  );

  // 4. CrÃ©ation des Menus Journaliers (Dates uniques : Hier, Aujourd'hui, Demain)
  console.log('ðŸ“… CrÃ©ation des menus du jour avec dates uniques...');
  const yesterday = getFormattedDate(-1);
  const today = getFormattedDate(0);
  const tomorrow = getFormattedDate(1);

  const menuItems = dishes.slice(0, 8).map((dish, idx) => ({
    dishId: dish._id,
    isAvailable: idx !== 3, // Le 4Ã¨me plat est marquÃ© indisponible pour tester la gestion des ruptures
    dailyStockLimit: 50,
  }));

  const demoMenus = [
    {
      date: yesterday,
      isPublished: true,
      items: menuItems,
    },
    {
      date: today,
      isPublished: true,
      items: menuItems,
    },
    {
      date: tomorrow,
      isPublished: true,
      items: menuItems,
    },
  ];
  await Promise.all(
    demoMenus.map((menu) =>
      Menu.updateOne(
        { date: menu.date },
        { $setOnInsert: menu },
        { upsert: true, runValidators: true },
      ),
    ),
  );

  console.log('\n================================================================');
  console.log('âœ… BASE DE DONNÃ‰ES PEUPLÃ‰E AVEC SUCCÃˆS (Seed DÃ©veloppeur 2) !');
  console.log('================================================================');
  console.log('ðŸ” COMPTES DE TEST CRÃ‰Ã‰S :');
  console.log('   1. Administrateur : admin@campuseats.univ.edu   | MDP: Admin1234!');
  console.log('   2. Personnel      : staff@campuseats.univ.edu   | MDP: Staff1234!');
  console.log('   3. Ã‰tudiant 1     : student@campuseats.univ.edu | MDP: Student1234!');
  console.log('   4. Ã‰tudiant 2     : student2@campuseats.univ.edu| MDP: Student1234!');
  console.log('----------------------------------------------------------------');
  console.log(`ðŸ² Plats enregistrÃ©s : ${dishes.length} plats`);
  console.log(`ðŸ“… Menus configurÃ©s  : 3 menus (Hier: ${yesterday}, Aujourd'hui: ${today}, Demain: ${tomorrow})`);
  console.log('================================================================\n');

  await mongoose.disconnect();
}

seedDatabase().catch(async (err) => {
  console.error('âŒ Erreur lors de l\'exÃ©cution du seed :', err);
  await mongoose.disconnect();
  process.exitCode = 1;
});

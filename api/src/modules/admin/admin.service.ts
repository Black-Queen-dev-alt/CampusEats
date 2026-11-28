import { Order } from '../orders/order.model';
import { Menu } from '../menus/menu.model';
import { TimeSlot } from '../time-slots/time-slot.model';

export class AdminService {
  static async getDashboard() {
    const now = new Date();

    // Date du jour au format YYYY-MM-DD (UTC).
    const today = now.toISOString().slice(0, 10);

    const startOfToday = new Date(`${today}T00:00:00.000Z`);
    const startOfTomorrow = new Date(startOfToday);
    startOfTomorrow.setUTCDate(startOfTomorrow.getUTCDate() + 1);

    // Début de la période de 7 jours, aujourd'hui inclus.
    const startOfWeek = new Date(startOfToday);
    startOfWeek.setUTCDate(startOfWeek.getUTCDate() - 6);

    // Statistiques des commandes.
    const [
      ordersToday,
      receivedOrders,
      preparingOrders,
      readyOrders,
      withdrawnOrders,
      cancelledOrders,
      publishedMenus,
      totalMenus,
      availableSlots,
      fullSlots,
      ordersEvolution,
      recentOrders,
      orderValues,
    ] = await Promise.all([
      Order.countDocuments({
        createdAt: {
          $gte: startOfToday,
          $lt: startOfTomorrow,
        },
      }),

      Order.countDocuments({ status: 'received' }),
      Order.countDocuments({ status: 'preparing' }),
      Order.countDocuments({ status: 'ready' }),
      Order.countDocuments({ status: 'withdrawn' }),
      Order.countDocuments({ status: 'cancelled' }),

      // Menus.
      Menu.countDocuments({ isPublished: true }),
      Menu.countDocuments(),

      // Créneaux futurs disponibles et complets.
      TimeSlot.countDocuments({
        date: { $gte: today },
        $expr: { $lt: ['$reservedCount', '$capacity'] },
      }),

      TimeSlot.countDocuments({
        date: { $gte: today },
        $expr: { $gte: ['$reservedCount', '$capacity'] },
      }),

      // Évolution des commandes sur les 7 derniers jours.
      Order.aggregate([
        {
          $match: {
            createdAt: {
              $gte: startOfWeek,
              $lt: startOfTomorrow,
            },
          },
        },
        {
          $group: {
            _id: {
              $dateToString: {
                format: '%Y-%m-%d',
                date: '$createdAt',
                timezone: 'UTC',
              },
            },
            count: { $sum: 1 },
          },
        },
        { $sort: { _id: 1 } },
      ]),

      // Les 5 commandes les plus récentes.
      Order.find()
        .sort({ createdAt: -1 })
        .limit(5)
        .populate('studentId', 'fullName email')
        .populate('slotId', 'date startTime endTime'),

      // Valeur estimée des commandes hors annulations.
      Order.aggregate([
        {
          $match: {
            status: { $ne: 'cancelled' },
          },
        },
        { $unwind: '$lines' },
        {
          $group: {
            _id: null,
            totalFcfa: {
              $sum: {
                $multiply: [
                  { $ifNull: ['$lines.unitPriceInFcfa', 0] },
                  { $ifNull: ['$lines.quantity', 0] },
                ],
              },
            },
          },
        },
      ]),
    ]);

    // Préparer les 7 jours, même ceux sans commande.
    const evolutionByDate = new Map<string, number>();

    for (const item of ordersEvolution) {
      evolutionByDate.set(item._id, item.count);
    }

    const weeklyEvolution = [];

    for (let i = 0; i < 7; i++) {
      const date = new Date(startOfWeek);
      date.setUTCDate(date.getUTCDate() + i);

      const dateString = date.toISOString().slice(0, 10);

      weeklyEvolution.push({
        date: dateString,
        count: evolutionByDate.get(dateString) ?? 0,
      });
    }

    const totalOrderValueInFcfa = orderValues[0]?.totalFcfa ?? 0;

    return {
      date: today,

      ordersToday,

      ordersByStatus: {
        received: receivedOrders,
        preparing: preparingOrders,
        ready: readyOrders,
        withdrawn: withdrawnOrders,
        cancelled: cancelledOrders,
      },

      publishedMenus,
      totalMenus,

      availableSlots,
      fullSlots,

      ordersEvolution: weeklyEvolution,

      recentOrders,

      totalOrderValueInFcfa,
    };
  }
}
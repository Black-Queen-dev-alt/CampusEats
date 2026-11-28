import { Router } from 'express';
import { getDashboard } from './admin.controller';
import { authorize } from '../auth/auth.middleware';

const router = Router();

// GET /admin/dashboard
// Accès réservé aux administrateurs authentifiés.
router.get('/dashboard', authorize(['admin']), getDashboard);

export const adminRoutes = router;
import { Router } from 'express';
import { DishController } from './dish.controller';
import { authenticate } from '../../common/middlewares/auth.middleware';
import { authorize } from '../../common/middlewares/role.middleware';
import { validate, validateParams, validateQuery } from '../../common/middlewares/validate.middleware';
import {
  createDishSchema,
  dishIdParamsSchema,
  listDishesQuerySchema,
  updateDishSchema,
} from './dish.schema';
import { parseImageUpload } from '../../common/middlewares/image-upload.middleware';

export const dishRoutes = Router();

// 1. Lecture du catalogue (Utilisateurs connectés : étudiants, personnel, admin)
dishRoutes.get('/', authenticate, validateQuery(listDishesQuerySchema), DishController.list);
dishRoutes.get('/:id', authenticate, validateParams(dishIdParamsSchema), DishController.getById);

// 2. Gestion du catalogue (Réservé strictement à l'Administrateur - Règle RG11)
dishRoutes.post(
  '/image',
  authenticate,
  authorize('admin'),
  parseImageUpload,
  DishController.uploadImage,
);
dishRoutes.post('/', authenticate, authorize('admin'), validate(createDishSchema), DishController.create);
dishRoutes.patch(
  '/:id',
  authenticate,
  authorize('admin'),
  validateParams(dishIdParamsSchema),
  validate(updateDishSchema),
  DishController.update,
);

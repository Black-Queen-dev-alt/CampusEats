import { Request, Response, NextFunction } from 'express';
import { v2 as cloudinary } from 'cloudinary';
import { AppError } from '../../common/errors/app-error';
import { env } from '../../config/env';
import { DishService } from './dish.service';

export class DishController {
  static async list(req: Request, res: Response, next: NextFunction) {
    try {
      const result = await DishService.listDishes(req.query);
      res.status(200).json({
        success: true,
        data: result.dishes,
        pagination: result.pagination,
      });
    } catch (error) {
      next(error);
    }
  }

  static async getById(req: Request, res: Response, next: NextFunction) {
    try {
      const id = Array.isArray(req.params.id) ? req.params.id[0] : req.params.id;
      const dish = await DishService.getDishById(id, req.user?.role === 'admin');
      res.status(200).json({
        success: true,
        data: dish,
      });
    } catch (error) {
      next(error);
    }
  }

  static async create(req: Request, res: Response, next: NextFunction) {
    try {
      const dish = await DishService.createDish(req.body);
      res.status(201).json({
        success: true,
        data: dish,
      });
    } catch (error) {
      next(error);
    }
  }

  static async uploadImage(req: Request, res: Response, next: NextFunction) {
    try {
      const file = req.file;
      if (!file) {
        throw AppError.badRequest('Ajoutez une photo à téléverser.');
      }

      const { CLOUDINARY_CLOUD_NAME, CLOUDINARY_API_KEY, CLOUDINARY_API_SECRET } = env;
      if (!CLOUDINARY_CLOUD_NAME || !CLOUDINARY_API_KEY || !CLOUDINARY_API_SECRET) {
        throw new AppError(
          503,
          'Le stockage des photos n’est pas configuré sur le serveur.',
          'IMAGE_STORAGE_NOT_CONFIGURED',
        );
      }

      cloudinary.config({
        cloud_name: CLOUDINARY_CLOUD_NAME,
        api_key: CLOUDINARY_API_KEY,
        api_secret: CLOUDINARY_API_SECRET,
      });

      const uploaded = await new Promise<{ secure_url: string }>((resolve, reject) => {
        const stream = cloudinary.uploader.upload_stream(
          { folder: 'campuseats/dishes', resource_type: 'image' },
          (error, result) => {
            if (error) {
              reject(error);
            } else if (!result) {
              reject(new Error('Cloudinary n’a pas retourné la photo téléversée.'));
            } else {
              resolve(result);
            }
          },
        );
        stream.end(file.buffer);
      });

      res.status(201).json({
        success: true,
        data: { photoUrl: uploaded.secure_url },
      });
    } catch (error) {
      next(error);
    }
  }

  static async update(req: Request, res: Response, next: NextFunction) {
    try {
      const id = Array.isArray(req.params.id) ? req.params.id[0] : req.params.id;
      const dish = await DishService.updateDish(id, req.body);
      res.status(200).json({
        success: true,
        data: dish,
      });
    } catch (error) {
      next(error);
    }
  }
}

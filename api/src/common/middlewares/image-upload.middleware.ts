import { Request, Response, NextFunction } from 'express';
import multer from 'multer';
import { AppError } from '../../common/errors/app-error';

const imageUpload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024, files: 1 },
  fileFilter: (_req, file, callback) => {
    if (!['image/jpeg', 'image/png', 'image/webp'].includes(file.mimetype)) {
      callback(AppError.unprocessable('Choisissez une image JPG, PNG ou WEBP.'));
      return;
    }

    callback(null, true);
  },
});

export function parseImageUpload(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  imageUpload.single('image')(req, res, (error) => {
    if (error instanceof multer.MulterError && error.code === 'LIMIT_FILE_SIZE') {
      return next(new AppError(413, 'La photo ne doit pas dépasser 5 Mo.', 'IMAGE_TOO_LARGE'));
    }

    next(error);
  });
}

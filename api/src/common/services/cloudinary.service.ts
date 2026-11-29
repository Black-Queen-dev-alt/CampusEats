import { v2 as cloudinary } from 'cloudinary';
import { AppError } from '../errors/app-error';
import { env } from '../../config/env';

export async function uploadImage(buffer: Buffer, folder: string): Promise<string> {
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
      { folder, resource_type: 'image' },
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
    stream.end(buffer);
  });

  return uploaded.secure_url;
}

import { Request, Response, NextFunction } from 'express';
import { AdminService } from './admin.service';

export async function getDashboard(
  _req: Request,
  res: Response,
  next: NextFunction,
) {
  try {
    const dashboard = await AdminService.getDashboard();

    res.status(200).json({
      success: true,
      data: dashboard,
    });
  } catch (error) {
    next(error);
  }
}
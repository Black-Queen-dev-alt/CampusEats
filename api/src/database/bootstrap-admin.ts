import dotenv from 'dotenv';
import mongoose from 'mongoose';
import { ZodError } from 'zod';
import { hashPassword } from '../common/utils/hash';
import { User } from '../modules/users/user.model';
import { parseAdminBootstrapConfig } from './admin-bootstrap-config';

dotenv.config();

function getSafeErrorDetails(error: unknown): string {
  if (!(error instanceof Error)) {
    return 'unknown error';
  }

  const code = 'code' in error ? error.code : undefined;
  const codeSuffix =
    typeof code === 'number' || typeof code === 'string' ? `, code ${code}` : '';
  const safeMessage = error.message.replace(
    /mongodb(?:\+srv)?:\/\/[^\s"'<>]+/gi,
    'mongodb://[redacted]',
  );

  return `${error.name}${codeSuffix}: ${safeMessage}`;
}

async function bootstrapAdmin(): Promise<void> {
  const config = parseAdminBootstrapConfig(process.env);
  const email = config.BOOTSTRAP_ADMIN_EMAIL;

  await mongoose.connect(config.MONGO_URI);
  try {
    const existing = await User.exists({ email });
    if (existing) {
      throw new Error(
        `Un compte existe déjà pour ${email}; aucune modification effectuée.`,
      );
    }

    await User.create({
      email,
      password: await hashPassword(config.BOOTSTRAP_ADMIN_PASSWORD),
      fullName: config.BOOTSTRAP_ADMIN_FULL_NAME,
      role: 'admin',
      status: 'actif',
    });

    console.log(`Compte administrateur créé pour ${email}.`);
  } finally {
    await mongoose.disconnect();
  }
}

bootstrapAdmin().catch((error: unknown) => {
  if (error instanceof ZodError) {
    const invalidFields = [
      ...new Set(error.issues.map((issue) => issue.path.join('.'))),
    ];
    console.error(
      `Configuration invalide pour : ${invalidFields.join(', ')}`,
    );
  } else if (
    error instanceof Error &&
    error.message.startsWith('Un compte existe déjà pour ')
  ) {
    console.error(error.message);
  } else {
    console.error(
      `Création impossible (${getSafeErrorDetails(error)}). Vérifiez les accès MongoDB et la configuration.`,
    );
  }
  process.exitCode = 1;
});

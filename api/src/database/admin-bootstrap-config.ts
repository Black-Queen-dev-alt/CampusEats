import { z } from 'zod';

const adminBootstrapSchema = z.object({
  MONGO_URI: z.string().min(1),
  BOOTSTRAP_ADMIN_EMAIL: z.string().trim().toLowerCase().email(),
  BOOTSTRAP_ADMIN_PASSWORD: z
    .string()
    .min(12)
    .max(128)
    .regex(/[A-Z]/)
    .regex(/[a-z]/)
    .regex(/\d/)
    .regex(/[^A-Za-z0-9]/),
  BOOTSTRAP_ADMIN_FULL_NAME: z.string().trim().min(2).max(100),
  BOOTSTRAP_ADMIN_CONFIRM: z.literal('CREATE_ONE_ADMIN'),
});

export type AdminBootstrapConfig = z.infer<typeof adminBootstrapSchema>;

export function parseAdminBootstrapConfig(
  environment: NodeJS.ProcessEnv,
): AdminBootstrapConfig {
  return adminBootstrapSchema.parse(environment);
}

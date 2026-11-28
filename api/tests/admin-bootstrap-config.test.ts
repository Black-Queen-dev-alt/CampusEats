import { describe, expect, it } from 'vitest';
import { parseAdminBootstrapConfig } from '../src/database/admin-bootstrap-config';

const validConfig = {
  MONGO_URI: 'mongodb://localhost:27017/campuseats',
  BOOTSTRAP_ADMIN_EMAIL: ' Admin@CampusEats.test ',
  BOOTSTRAP_ADMIN_PASSWORD: 'StrongAdmin123!',
  BOOTSTRAP_ADMIN_FULL_NAME: 'Campus Admin',
  BOOTSTRAP_ADMIN_CONFIRM: 'CREATE_ONE_ADMIN',
};

describe('admin bootstrap configuration', () => {
  it('normalizes the email and requires explicit confirmation', () => {
    expect(parseAdminBootstrapConfig(validConfig).BOOTSTRAP_ADMIN_EMAIL).toBe(
      'admin@campuseats.test',
    );
    expect(() =>
      parseAdminBootstrapConfig({
        ...validConfig,
        BOOTSTRAP_ADMIN_CONFIRM: '',
      }),
    ).toThrow();
  });

  it('rejects weak passwords', () => {
    expect(() =>
      parseAdminBootstrapConfig({
        ...validConfig,
        BOOTSTRAP_ADMIN_PASSWORD: 'Admin123!',
      }),
    ).toThrow();
  });
});

-- Zoovira Seed Data
-- كلمة المرور لجميع الحسابات: Test@1234
-- Hash: $2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMUMMq4sP5wGHTW3aOfT0E7ySG

INSERT INTO users (name, email, phone, password_hash, role, is_verified) VALUES
  ('أدمن Zoovira',   'admin@zoovira.com',  '0500000001', '$2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMUMMq4sP5wGHTW3aOfT0E7ySG', 'admin', true),
  ('د. نورة الحربي', 'noura@zoovira.com',  '0500000002', '$2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMUMMq4sP5wGHTW3aOfT0E7ySG', 'provider', true),
  ('محمد العتيبي',   'user1@zoovira.com',  '0500000003', '$2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMUMMq4sP5wGHTW3aOfT0E7ySG', 'user', true)
ON CONFLICT DO NOTHING;

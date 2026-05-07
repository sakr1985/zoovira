-- Zoovira Database Schema
-- Run: psql $DATABASE_URL -f database/migrations/001_full_schema.sql

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS users (
  id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name          VARCHAR(100) NOT NULL,
  email         VARCHAR(150) UNIQUE NOT NULL,
  phone         VARCHAR(20)  UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role          VARCHAR(20)  DEFAULT 'user' CHECK (role IN ('user','provider','admin')),
  avatar_url    TEXT,
  is_verified   BOOLEAN DEFAULT FALSE,
  is_active     BOOLEAN DEFAULT TRUE,
  fcm_token     TEXT,
  created_at    TIMESTAMP DEFAULT NOW(),
  updated_at    TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS providers (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id         UUID REFERENCES users(id) ON DELETE CASCADE,
  business_name   VARCHAR(200) NOT NULL,
  category        VARCHAR(50) NOT NULL CHECK (category IN ('clinic','mobile_clinic','pet_shop','breeder','consultation','hotel')),
  description     TEXT,
  address         TEXT,
  city            VARCHAR(100),
  lat             DECIMAL(10,8),
  lng             DECIMAL(11,8),
  phone           VARCHAR(20),
  logo_url        TEXT,
  images          TEXT[],
  working_hours   JSONB DEFAULT '{"start":"08:00","end":"20:00"}',
  subscription    VARCHAR(20) DEFAULT 'basic' CHECK (subscription IN ('basic','premium','vip')),
  commission_rate DECIMAL(5,2) DEFAULT 10.00,
  is_approved     BOOLEAN DEFAULT FALSE,
  is_active       BOOLEAN DEFAULT TRUE,
  rating          DECIMAL(3,2) DEFAULT 0,
  review_count    INTEGER DEFAULT 0,
  created_at      TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS pets (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  owner_id    UUID REFERENCES users(id) ON DELETE CASCADE,
  name        VARCHAR(100) NOT NULL,
  species     VARCHAR(50) NOT NULL,
  breed       VARCHAR(100),
  gender      VARCHAR(10),
  birth_date  DATE,
  weight      DECIMAL(5,2),
  avatar_url  TEXT,
  is_active   BOOLEAN DEFAULT TRUE,
  created_at  TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS vaccinations (
  id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  pet_id       UUID REFERENCES pets(id) ON DELETE CASCADE,
  vaccine_name VARCHAR(150) NOT NULL,
  given_date   DATE NOT NULL,
  next_date    DATE,
  given_by     VARCHAR(200),
  created_at   TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS bookings (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id         UUID REFERENCES users(id),
  provider_id     UUID REFERENCES providers(id),
  pet_id          UUID REFERENCES pets(id),
  service_type    VARCHAR(100),
  booking_date    DATE NOT NULL,
  booking_time    TIME NOT NULL,
  status          VARCHAR(30) DEFAULT 'pending' CHECK (status IN ('pending','confirmed','in_progress','completed','cancelled','no_show')),
  total_price     DECIMAL(10,2),
  commission      DECIMAL(10,2),
  notes           TEXT,
  cancellation_reason TEXT,
  created_at      TIMESTAMP DEFAULT NOW(),
  updated_at      TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS consultations (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID REFERENCES users(id),
  doctor_id   UUID REFERENCES providers(id),
  pet_id      UUID REFERENCES pets(id),
  type        VARCHAR(20) DEFAULT 'chat',
  status      VARCHAR(20) DEFAULT 'waiting',
  price       DECIMAL(10,2),
  summary     TEXT,
  started_at  TIMESTAMP,
  ended_at    TIMESTAMP,
  created_at  TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS messages (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  consultation_id UUID REFERENCES consultations(id) ON DELETE CASCADE,
  sender_id       UUID REFERENCES users(id),
  content         TEXT,
  type            VARCHAR(20) DEFAULT 'text',
  is_read         BOOLEAN DEFAULT FALSE,
  created_at      TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS payments (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID REFERENCES users(id),
  booking_id  UUID REFERENCES bookings(id),
  amount      DECIMAL(10,2) NOT NULL,
  commission  DECIMAL(10,2),
  method      VARCHAR(30),
  status      VARCHAR(20) DEFAULT 'pending',
  hyperpay_id VARCHAR(200),
  created_at  TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS reviews (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID REFERENCES users(id),
  provider_id UUID REFERENCES providers(id),
  booking_id  UUID REFERENCES bookings(id),
  rating      INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment     TEXT,
  is_approved BOOLEAN DEFAULT TRUE,
  created_at  TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS notifications (
  id         UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id    UUID REFERENCES users(id) ON DELETE CASCADE,
  title      VARCHAR(200) NOT NULL,
  body       TEXT,
  type       VARCHAR(50),
  is_read    BOOLEAN DEFAULT FALSE,
  data       JSONB,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS articles (
  id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  author_id    UUID REFERENCES users(id),
  title        VARCHAR(300) NOT NULL,
  slug         VARCHAR(300) UNIQUE NOT NULL,
  excerpt      TEXT,
  content      TEXT NOT NULL,
  cover_image  TEXT,
  category     VARCHAR(50),
  tags         TEXT[],
  read_time_mins INTEGER DEFAULT 5,
  view_count   INTEGER DEFAULT 0,
  is_published BOOLEAN DEFAULT FALSE,
  published_at TIMESTAMP,
  created_at   TIMESTAMP DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_providers_cat    ON providers(category);
CREATE INDEX IF NOT EXISTS idx_providers_city   ON providers(city);
CREATE INDEX IF NOT EXISTS idx_bookings_user    ON bookings(user_id);
CREATE INDEX IF NOT EXISTS idx_bookings_prov    ON bookings(provider_id);
CREATE INDEX IF NOT EXISTS idx_pets_owner       ON pets(owner_id);
CREATE INDEX IF NOT EXISTS idx_notifs_user      ON notifications(user_id, is_read);

-- Trigger: تحديث تقييم المزود
CREATE OR REPLACE FUNCTION update_provider_rating()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE providers SET
    rating = (SELECT COALESCE(AVG(rating::DECIMAL),0) FROM reviews WHERE provider_id=NEW.provider_id AND is_approved=true),
    review_count = (SELECT COUNT(*) FROM reviews WHERE provider_id=NEW.provider_id AND is_approved=true)
  WHERE id = NEW.provider_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_update_rating ON reviews;
CREATE TRIGGER trg_update_rating
AFTER INSERT OR UPDATE ON reviews
FOR EACH ROW EXECUTE FUNCTION update_provider_rating();

-- =====================================================
-- PTCommunication 데이터베이스 스키마
-- 환자 예약·연락 전용 (진단·처방 정보 없음)
-- =====================================================

-- 환자 계정
create table if not exists patient_accounts (
  id                    uuid primary key references auth.users(id) on delete cascade,
  name                  text not null,
  birth_date            date not null,
  phone                 text,
  email                 text not null,
  chart_number          text,          -- HospitalChart 연결 (병원에서 입력)
  consent_personal_info boolean not null default false,
  consent_sensitive     boolean not null default false,
  consented_at          timestamptz,
  created_at            timestamptz not null default now()
);

-- 가입 시 patient_accounts 자동 생성
create or replace function handle_new_patient()
returns trigger language plpgsql security definer as $$
begin
  insert into patient_accounts(id, name, birth_date, phone, email)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name',''),
    coalesce((new.raw_user_meta_data->>'birth_date')::date, current_date),
    new.raw_user_meta_data->>'phone',
    new.email
  ) on conflict (id) do nothing;
  return new;
end;
$$;

create or replace trigger on_patient_signup
  after insert on auth.users
  for each row execute procedure handle_new_patient();

-- 예약 (진단명 없음 - 정신건강복지법 낙인 방지)
create table if not exists appointments (
  id               uuid primary key default gen_random_uuid(),
  patient_id       uuid not null references patient_accounts(id),
  scheduled_at     timestamptz not null,
  appointment_type text not null default 'outpatient'
                   check (appointment_type in ('outpatient','checkup','consultation')),
  status           text not null default 'confirmed'
                   check (status in ('confirmed','pending','cancelled','completed','change_requested')),
  doctor_name      text,       -- 의사 이름만 (진단 없음)
  notes            text,       -- 환자 메모
  created_by_staff uuid,       -- 병원 직원이 생성
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

create trigger appointments_updated_at
  before update on appointments
  for each row execute procedure update_updated_at();

-- 진료팀 문의 메시지 (예약 관련만)
create table if not exists patient_messages (
  id               uuid primary key default gen_random_uuid(),
  patient_id       uuid not null references patient_accounts(id),
  content          text not null,
  is_from_patient  boolean not null default true,
  appointment_id   uuid references appointments(id),
  is_read          boolean not null default false,
  created_at       timestamptz not null default now()
);

-- 개인정보 동의 이력 (개인정보보호법)
create table if not exists patient_consents (
  id            uuid primary key default gen_random_uuid(),
  patient_id    uuid not null references patient_accounts(id),
  consent_type  text not null,
  consented     boolean not null,
  consented_at  timestamptz not null default now()
);

-- 복약 알림 (약 이름 없음)
create table if not exists medication_reminders (
  id             uuid primary key default gen_random_uuid(),
  patient_id     uuid not null references patient_accounts(id),
  reminder_label text not null,  -- "아침 약", "저녁 약" 등 (약품명 없음)
  time_of_day    text not null,  -- HH:mm
  is_enabled     boolean not null default true,
  created_at     timestamptz not null default now()
);

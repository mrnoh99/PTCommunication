-- =====================================================
-- Row Level Security: 환자는 본인 데이터만 접근
-- =====================================================
alter table patient_accounts    enable row level security;
alter table appointments        enable row level security;
alter table patient_messages    enable row level security;
alter table patient_consents    enable row level security;
alter table medication_reminders enable row level security;

-- [patient_accounts] 본인만
create policy "환자계정_본인" on patient_accounts
  using (id = auth.uid());

-- [appointments] 본인 예약만
create policy "예약_본인조회" on appointments for select
  using (patient_id = auth.uid());

create policy "예약_본인변경" on appointments for update
  using (patient_id = auth.uid())
  with check (status in ('cancelled','change_requested'));

-- 환자는 예약 직접 생성 불가 (병원에서만 생성)
create policy "예약_생성불가" on appointments for insert
  with check (false);

-- [messages] 본인 메시지만
create policy "메시지_본인" on patient_messages
  using (patient_id = auth.uid());

create policy "메시지_발신" on patient_messages for insert
  with check (patient_id = auth.uid() and is_from_patient = true);

-- [consents] 본인만
create policy "동의_본인" on patient_consents
  using (patient_id = auth.uid());

-- [reminders] 본인만
create policy "알림_본인" on medication_reminders
  using (patient_id = auth.uid());

grant usage on schema public to authenticated, anon;
grant select, insert, update on all tables in schema public to authenticated;

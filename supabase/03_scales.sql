-- =====================================================
-- 대기 중 자가설문 브리지 테이블 (한국인 정신건강 척도)
-- 병원(HospitalChart)과 환자앱(PTCommunication)이 공유하는 교환 테이블.
-- 연결 키: chart_number (patient_accounts.chart_number ↔ patients.chart_number)
--
-- 흐름: 병원이 요청(status='requested') → 환자가 대기 중 응답·제출
--       (status='submitted') → 병원 차트가 assessment_scales 로 반영
--       (status='imported').
--
-- 낙인 방지: 환자앱은 점수·해석을 표시하지 않음. 이 테이블에는 진단 정보 없음.
-- =====================================================
create table if not exists scale_requests (
  id              uuid primary key default gen_random_uuid(),
  chart_number    text not null,               -- 병원 차트번호 (환자 연결)
  scale_type      text not null                -- NDS / NAS / NSS
                  check (scale_type in ('NDS','NAS','NSS')),
  status          text not null default 'requested'
                  check (status in ('requested','submitted','imported')),
  item_responses  jsonb,                        -- 환자 응답 (0~3 배열)
  raw_score       int,                          -- 합산 점수 (환자앱 미표시)
  requested_by    uuid,                         -- 병원 직원 id
  requested_at    timestamptz not null default now(),
  submitted_at    timestamptz,
  created_at      timestamptz not null default now()
);
create index if not exists idx_scale_requests_chart
  on scale_requests(chart_number, status);

alter table scale_requests enable row level security;

-- 헬퍼: 현재 로그인 환자의 차트번호
create or replace function my_chart_number()
returns text language sql security definer stable as $$
  select chart_number from patient_accounts where id = auth.uid();
$$;

-- 환자는 본인 차트번호의 설문만 조회 (요청·제출 상태 모두)
create policy "설문_본인조회" on scale_requests for select
  using (chart_number is not null and chart_number = my_chart_number());

-- 환자는 본인 설문에 응답 제출만 가능 (requested → submitted)
-- 상태를 submitted 로만 바꿀 수 있고, requested 행에 한함
create policy "설문_본인제출" on scale_requests for update
  using (chart_number = my_chart_number() and status = 'requested')
  with check (chart_number = my_chart_number() and status = 'submitted');

grant select, update on scale_requests to authenticated;

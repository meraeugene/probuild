-- GMEA demo seed (projects, rentals, expenses). Paste into the Supabase SQL editor and run.
--
-- Needs: the GMEA migrations applied and an active GMEA account (role 'gmea'), e.g. from
-- scripts/seed-demo.mjs. Every row uses a fixed demo id and `on conflict (id) do nothing`,
-- so running it again adds nothing new. Dates are relative to today in Asia/Manila, so the
-- dashboard charts always show recent months. Remove with scripts/clear-data.mjs.
--
-- Contents:
--   4 GMEA projects (3 active, 1 completed) with payment terms, received payments,
--     partners and expenses
--   10 company operating expenses
--   6 rental equipment units, 2 rental bookings with items and payments
--   5 customer rental income entries (rentals page) and 9 rental expenses

do $seed$
declare
  actor uuid;
  today date := (now() at time zone 'Asia/Manila')::date;
  fuel uuid; diesel uuid; maint uuid; repair uuid; parts uuid; driver uuid; operator uuid;
begin
  select id into actor from public.profiles
  where role::text = 'gmea' and is_active
  order by created_at limit 1;
  if actor is null then
    raise exception 'No active GMEA account found. Create one first (scripts/seed-demo.mjs).';
  end if;

  select id into fuel     from public.gmea_rental_expense_categories where lower(name) = 'gasoline';
  select id into diesel   from public.gmea_rental_expense_categories where lower(name) = 'diesel/fuel';
  select id into maint    from public.gmea_rental_expense_categories where lower(name) = 'maintenance';
  select id into repair   from public.gmea_rental_expense_categories where lower(name) = 'repair';
  select id into parts    from public.gmea_rental_expense_categories where lower(name) = 'parts';
  select id into driver   from public.gmea_rental_expense_categories where lower(name) = 'driver';
  select id into operator from public.gmea_rental_expense_categories where lower(name) = 'operator';
  if diesel is null or maint is null or driver is null then
    raise exception 'Rental expense categories are missing. Apply the GMEA migrations first.';
  end if;

  -- ------------------------------------------------------------------------------------
  -- Projects (Electronics & Solar)
  -- ------------------------------------------------------------------------------------
  insert into public.gmea_projects
    (id, name, title, color, client, location, contract_amount, tax_rate, duration, status,
     completed_at, completed_by, created_by, updated_by, created_at, updated_at)
  values
    ('a1000000-0000-4000-8000-000000000001', '10 kW Rooftop Solar', '10 kW Rooftop Solar', '#0F766E',
     'Dela Cruz Residence', 'Cagayan de Oro City', 780000.00, 0, '45 days', 'active', null, null,
     actor, actor, (today - 150)::timestamp at time zone 'Asia/Manila', now()),
    ('a1000000-0000-4000-8000-000000000002', 'CCTV & Fire Alarm', 'CCTV & Fire Alarm', '#2563EB',
     'Limketkai Warehouse 3', 'Cagayan de Oro City', 1250000.00, 12, '60 days', 'active', null, null,
     actor, actor, (today - 110)::timestamp at time zone 'Asia/Manila', now()),
    ('a1000000-0000-4000-8000-000000000003', 'Solar Street Lights (24 units)', 'Solar Street Lights', '#CA8A04',
     'Barangay Lumbia', 'Lumbia, Cagayan de Oro', 960000.00, 0, '30 days', 'active', null, null,
     actor, actor, (today - 60)::timestamp at time zone 'Asia/Manila', now()),
    ('a1000000-0000-4000-8000-000000000004', 'Office Electrical Rewiring', 'Office Rewiring', '#7C3AED',
     'Mindanao Agri Supply', 'Iligan City', 420000.00, 0, '21 days', 'completed',
     (today - 20)::timestamp at time zone 'Asia/Manila', actor,
     actor, actor, (today - 175)::timestamp at time zone 'Asia/Manila', now())
  on conflict (id) do nothing;

  -- Payment terms (sum = contract amount)
  insert into public.gmea_collections (id, project_id, data) values
    ('a2000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000001',
     '{"description":"Down payment","value_mode":"percentage","percentage":50,"amount":390000,"notes":"","sort_order":0}'),
    ('a2000000-0000-4000-8000-000000000012', 'a1000000-0000-4000-8000-000000000001',
     '{"description":"Upon delivery of panels","value_mode":"percentage","percentage":30,"amount":234000,"notes":"","sort_order":1}'),
    ('a2000000-0000-4000-8000-000000000013', 'a1000000-0000-4000-8000-000000000001',
     '{"description":"Completion and turnover","value_mode":"percentage","percentage":20,"amount":156000,"notes":"","sort_order":2}'),
    ('a2000000-0000-4000-8000-000000000021', 'a1000000-0000-4000-8000-000000000002',
     '{"description":"Down payment","value_mode":"percentage","percentage":30,"amount":375000,"notes":"","sort_order":0}'),
    ('a2000000-0000-4000-8000-000000000022', 'a1000000-0000-4000-8000-000000000002',
     '{"description":"Upon arrival of materials","value_mode":"percentage","percentage":70,"amount":875000,"notes":"","sort_order":1}'),
    ('a2000000-0000-4000-8000-000000000031', 'a1000000-0000-4000-8000-000000000003',
     '{"description":"Down payment","value_mode":"fixed","percentage":null,"amount":300000,"notes":"","sort_order":0}'),
    ('a2000000-0000-4000-8000-000000000032', 'a1000000-0000-4000-8000-000000000003',
     '{"description":"Balance upon completion","value_mode":"fixed","percentage":null,"amount":660000,"notes":"","sort_order":1}'),
    ('a2000000-0000-4000-8000-000000000041', 'a1000000-0000-4000-8000-000000000004',
     '{"description":"Down payment of the contract","value_mode":"percentage","percentage":80,"amount":336000,"notes":"","sort_order":0}'),
    ('a2000000-0000-4000-8000-000000000042', 'a1000000-0000-4000-8000-000000000004',
     '{"description":"Completion and final turnover","value_mode":"percentage","percentage":20,"amount":84000,"notes":"","sort_order":1}')
  on conflict (id) do nothing;

  -- Received payments
  insert into public.gmea_collection_receipts
    (id, project_id, term_id, amount, received_date, method, reference_number, notes, recorded_by, recorded_at)
  values
    ('a3000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000001', 'a2000000-0000-4000-8000-000000000011',
     390000.00, today - 145, 'Bank transfer', 'BDO-55120', '', actor, now()),
    ('a3000000-0000-4000-8000-000000000002', 'a1000000-0000-4000-8000-000000000001', 'a2000000-0000-4000-8000-000000000012',
     234000.00, today - 95, 'Check', 'CHK-001845', '', actor, now()),
    ('a3000000-0000-4000-8000-000000000003', 'a1000000-0000-4000-8000-000000000002', 'a2000000-0000-4000-8000-000000000021',
     375000.00, today - 105, 'Bank transfer', 'BPI-88231', '', actor, now()),
    ('a3000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000002', 'a2000000-0000-4000-8000-000000000022',
     400000.00, today - 40, 'Bank transfer', 'BPI-90412', 'Partial; balance on testing', actor, now()),
    ('a3000000-0000-4000-8000-000000000005', 'a1000000-0000-4000-8000-000000000003', 'a2000000-0000-4000-8000-000000000031',
     300000.00, today - 55, 'Check', 'LBP-22019', '', actor, now()),
    ('a3000000-0000-4000-8000-000000000006', 'a1000000-0000-4000-8000-000000000004', 'a2000000-0000-4000-8000-000000000041',
     336000.00, today - 170, 'Cash', '', '', actor, now()),
    ('a3000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000004', 'a2000000-0000-4000-8000-000000000042',
     84000.00, today - 20, 'Bank transfer', 'BDO-61007', '', actor, now())
  on conflict (id) do nothing;

  -- Partners
  insert into public.gmea_partners (id, project_id, data) values
    ('a4000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000001', '{"name":"Eng. Ruel Dumaguit","percentage":50,"sort_order":0}'),
    ('a4000000-0000-4000-8000-000000000012', 'a1000000-0000-4000-8000-000000000001', '{"name":"Sir Edward","percentage":50,"sort_order":1}'),
    ('a4000000-0000-4000-8000-000000000021', 'a1000000-0000-4000-8000-000000000002', '{"name":"Eng. Ruel Dumaguit","percentage":50,"sort_order":0}'),
    ('a4000000-0000-4000-8000-000000000022', 'a1000000-0000-4000-8000-000000000002', '{"name":"Sir Edward","percentage":50,"sort_order":1}'),
    ('a4000000-0000-4000-8000-000000000031', 'a1000000-0000-4000-8000-000000000003', '{"name":"Eng. Ruel Dumaguit","percentage":60,"sort_order":0}'),
    ('a4000000-0000-4000-8000-000000000032', 'a1000000-0000-4000-8000-000000000003', '{"name":"Sir Edward","percentage":40,"sort_order":1}'),
    ('a4000000-0000-4000-8000-000000000041', 'a1000000-0000-4000-8000-000000000004', '{"name":"Eng. Ruel Dumaguit","percentage":50,"sort_order":0}'),
    ('a4000000-0000-4000-8000-000000000042', 'a1000000-0000-4000-8000-000000000004', '{"name":"Sir Edward","percentage":50,"sort_order":1}')
  on conflict (id) do nothing;

  -- Project expenses (data shape = Expense in features/gmea-projects/types.ts)
  insert into public.gmea_expenses (id, project_id, data)
  select e.id::uuid, e.project_id::uuid, jsonb_build_object(
    'date', (today - e.days_ago)::text, 'description', e.description, 'category', e.category,
    'supplier', e.supplier, 'invoice_number', e.invoice, 'invoice_name', 'GMEA',
    'amount', e.amount, 'refunded_amount', 0, 'vat_mode', 'off', 'vat_rate', 0,
    'method', e.method, 'notes', '')
  from (values
    ('a5000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000001', 140, 'Solar panels 550W x 18', 'Materials', 'SunPower Mindanao', 'SI-10421', 297000.00, 'Bank transfer'),
    ('a5000000-0000-4000-8000-000000000002', 'a1000000-0000-4000-8000-000000000001', 138, 'Hybrid inverter 10 kW', 'Materials', 'SunPower Mindanao', 'SI-10422', 118000.00, 'Bank transfer'),
    ('a5000000-0000-4000-8000-000000000003', 'a1000000-0000-4000-8000-000000000001', 120, 'Mounting rails and clamps', 'Materials', 'CDO Steel Center', 'OR-5531', 38500.00, 'Cash'),
    ('a5000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000001', 100, 'Installer crew (2 weeks)', 'Labor / Payroll', 'GMEA crew', '', 56000.00, 'Cash'),
    ('a5000000-0000-4000-8000-000000000005', 'a1000000-0000-4000-8000-000000000001', 98, 'Truck delivery of panels', 'Delivery', 'JRS Trucking', 'DR-2210', 6500.00, 'Cash'),
    ('a5000000-0000-4000-8000-000000000006', 'a1000000-0000-4000-8000-000000000002', 100, 'IP cameras x 32, NVR x 2', 'Materials', 'Hikvision Davao', 'SI-77812', 286000.00, 'Bank transfer'),
    ('a5000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000002', 90, 'Fire alarm panel and detectors', 'Materials', 'Firestop Trading', 'SI-3390', 214500.00, 'Check'),
    ('a5000000-0000-4000-8000-000000000008', 'a1000000-0000-4000-8000-000000000002', 70, 'Cable trays and conduits', 'Materials', 'Wilcon Depot CDO', 'OR-88120', 72300.00, 'Cash'),
    ('a5000000-0000-4000-8000-000000000009', 'a1000000-0000-4000-8000-000000000002', 45, 'Technicians payroll', 'Labor / Payroll', 'GMEA crew', '', 96000.00, 'Cash'),
    ('a5000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000002', 30, 'Crew meals', 'Meals', 'Jollibee Limketkai', 'OR-1102', 4850.00, 'Cash'),
    ('a5000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000003', 50, 'Solar street light sets x 24', 'Materials', 'Solar Light PH', 'SI-4021', 408000.00, 'Bank transfer'),
    ('a5000000-0000-4000-8000-000000000012', 'a1000000-0000-4000-8000-000000000003', 35, 'Poles and base plates', 'Materials', 'CDO Steel Center', 'OR-5602', 96000.00, 'Cash'),
    ('a5000000-0000-4000-8000-000000000013', 'a1000000-0000-4000-8000-000000000003', 15, 'Boom truck fuel', 'Fuel', 'Petron Lumbia', 'OR-7781', 8400.00, 'Cash'),
    ('a5000000-0000-4000-8000-000000000014', 'a1000000-0000-4000-8000-000000000004', 168, 'THHN wires and breakers', 'Materials', 'Wilcon Depot Iligan', 'OR-4410', 142000.00, 'Cash'),
    ('a5000000-0000-4000-8000-000000000015', 'a1000000-0000-4000-8000-000000000004', 150, 'Electricians payroll', 'Labor / Payroll', 'GMEA crew', '', 88000.00, 'Cash'),
    ('a5000000-0000-4000-8000-000000000016', 'a1000000-0000-4000-8000-000000000004', 145, 'Agent commission', 'Commission', 'R. Bacus', '', 21000.00, 'Cash')
  ) as e(id, project_id, days_ago, description, category, supplier, invoice, amount, method)
  on conflict (id) do nothing;

  -- ------------------------------------------------------------------------------------
  -- Company operating expenses
  -- ------------------------------------------------------------------------------------
  insert into public.gmea_operation_expenses
    (id, date, category, description, amount, payee, method, reference, notes, created_by, updated_by)
  select o.id::uuid, today - o.days_ago, o.category, o.description, o.amount, o.payee, o.method, '', '', actor, actor
  from (values
    ('a6000000-0000-4000-8000-000000000001', 150, 'Salary', 'Office staff salary', 38000.00, 'Office staff', 'Bank transfer'),
    ('a6000000-0000-4000-8000-000000000002', 140, 'Electricity', 'Office electricity bill', 6420.00, 'CEPALCO', 'Cash'),
    ('a6000000-0000-4000-8000-000000000003', 120, 'Salary', 'Office staff salary', 38000.00, 'Office staff', 'Bank transfer'),
    ('a6000000-0000-4000-8000-000000000004', 110, 'Water', 'Office water bill', 980.00, 'COWD', 'Cash'),
    ('a6000000-0000-4000-8000-000000000005', 90, 'Salary', 'Office staff salary', 38000.00, 'Office staff', 'Bank transfer'),
    ('a6000000-0000-4000-8000-000000000006', 75, 'Transportation', 'Site visit fares', 1650.00, 'Various', 'Cash'),
    ('a6000000-0000-4000-8000-000000000007', 60, 'Salary', 'Office staff salary', 38000.00, 'Office staff', 'Bank transfer'),
    ('a6000000-0000-4000-8000-000000000008', 45, 'Electricity', 'Office electricity bill', 7105.00, 'CEPALCO', 'Cash'),
    ('a6000000-0000-4000-8000-000000000009', 30, 'Salary', 'Office staff salary', 38000.00, 'Office staff', 'Bank transfer'),
    ('a6000000-0000-4000-8000-000000000010', 5, 'Transportation', 'Supplier pickup fares', 920.00, 'Various', 'Cash')
  ) as o(id, days_ago, category, description, amount, payee, method)
  on conflict (id) do nothing;

  -- ------------------------------------------------------------------------------------
  -- Rentals: equipment
  -- ------------------------------------------------------------------------------------
  insert into public.gmea_rental_equipment
    (id, code, name, equipment_type, plate_number, description, default_rate, rate_unit, status, is_active, notes,
     created_by, updated_by)
  values
    ('a7000000-0000-4000-8000-000000000001', 'BT-01', 'Boom Truck 10T', 'Boom Truck', 'KAB 4521', '', 15000.00, 'day', 'on_rental', true, '', actor, actor),
    ('a7000000-0000-4000-8000-000000000002', 'BH-01', 'Backhoe Loader', 'Backhoe', 'KAC 1187', '', 12000.00, 'day', 'available', true, '', actor, actor),
    ('a7000000-0000-4000-8000-000000000003', 'DT-01', 'Dump Truck 6-wheeler', 'Dump Truck', 'KAD 9033', '', 8500.00, 'day', 'on_rental', true, '', actor, actor),
    ('a7000000-0000-4000-8000-000000000004', 'GS-01', 'Generator Set 45 kVA', 'Generator', '', '', 4500.00, 'day', 'available', true, '', actor, actor),
    ('a7000000-0000-4000-8000-000000000005', 'MC-01', 'Manlift 12m', 'Manlift', '', '', 6000.00, 'day', 'maintenance', true, 'Hydraulic hose replacement', actor, actor),
    ('a7000000-0000-4000-8000-000000000006', 'PM-01', 'Plate Compactor', 'Compactor', '', '', 1200.00, 'day', 'available', true, '', actor, actor)
  on conflict (id) do nothing;

  -- Rentals: bookings with items and payments
  insert into public.gmea_rentals
    (id, rental_number, customer_name, customer_contact, customer_address, site_location, start_date,
     expected_return_date, actual_return_date, status, notes, created_by, updated_by)
  values
    ('a8000000-0000-4000-8000-000000000001', 'RNT-DEMO-001', 'Velez Construction', '0917 555 0141', 'Carmen, CDO',
     'Pueblo de Oro, CDO', today - 10, today + 4, null, 'active', '', actor, actor),
    ('a8000000-0000-4000-8000-000000000002', 'RNT-DEMO-002', 'Northern Builders Corp.', '0918 555 0199', 'Opol, Misamis Oriental',
     'Opol Highway', today - 40, today - 30, today - 30, 'completed', '', actor, actor)
  on conflict (id) do nothing;

  insert into public.gmea_rental_items (id, rental_id, equipment_id, equipment_name, quantity, rate, rate_unit) values
    ('a9000000-0000-4000-8000-000000000001', 'a8000000-0000-4000-8000-000000000001', 'a7000000-0000-4000-8000-000000000001', 'Boom Truck 10T', 14, 15000.00, 'day'),
    ('a9000000-0000-4000-8000-000000000002', 'a8000000-0000-4000-8000-000000000001', 'a7000000-0000-4000-8000-000000000003', 'Dump Truck 6-wheeler', 14, 8500.00, 'day'),
    ('a9000000-0000-4000-8000-000000000003', 'a8000000-0000-4000-8000-000000000002', 'a7000000-0000-4000-8000-000000000002', 'Backhoe Loader', 10, 12000.00, 'day')
  on conflict (id) do nothing;

  insert into public.gmea_rental_payments
    (id, rental_id, amount, payment_date, payment_type, method, reference_number, notes, recorded_by)
  values
    ('aa000000-0000-4000-8000-000000000001', 'a8000000-0000-4000-8000-000000000001', 150000.00, today - 10, 'down_payment', 'Bank transfer', 'BDO-71220', '', actor),
    ('aa000000-0000-4000-8000-000000000002', 'a8000000-0000-4000-8000-000000000002', 60000.00, today - 40, 'down_payment', 'Cash', '', '', actor),
    ('aa000000-0000-4000-8000-000000000003', 'a8000000-0000-4000-8000-000000000002', 60000.00, today - 30, 'full_payment', 'Check', 'CHK-20931', '', actor)
  on conflict (id) do nothing;

  -- Rentals: customer income (the Rentals page). Payment shape matches save_gmea_customer_income.
  insert into public.gmea_rental_customer_income
    (id, client, location, service, total_amount, payments, created_by, created_at)
  select c.id::uuid, c.client, c.location, c.service, c.total,
    (select coalesce(jsonb_agg(jsonb_build_object(
       'id', p.pid, 'rental_id', c.id, 'amount', p.amount, 'payment_date', (today - p.days_ago)::text,
       'payment_type', p.ptype, 'method', p.method, 'reference_number', '', 'notes', '',
       'status', 'posted', 'recorded_by', actor, 'recorded_at', now(),
       'voided_by', null, 'voided_at', null, 'void_reason', '') order by p.days_ago desc), '[]'::jsonb)
     from (values
       ('ab000000-0000-4000-8000-000000000011', 'ab000000-0000-4000-8000-000000000001', 45000.00, 150, 'down_payment', 'Cash'),
       ('ab000000-0000-4000-8000-000000000012', 'ab000000-0000-4000-8000-000000000001', 45000.00, 135, 'full_payment', 'Cash'),
       ('ab000000-0000-4000-8000-000000000021', 'ab000000-0000-4000-8000-000000000002', 120000.00, 100, 'down_payment', 'Bank transfer'),
       ('ab000000-0000-4000-8000-000000000022', 'ab000000-0000-4000-8000-000000000002', 60000.00, 80, 'full_payment', 'Bank transfer'),
       ('ab000000-0000-4000-8000-000000000031', 'ab000000-0000-4000-8000-000000000003', 50000.00, 55, 'down_payment', 'GCash'),
       ('ab000000-0000-4000-8000-000000000041', 'ab000000-0000-4000-8000-000000000004', 96000.00, 25, 'full_payment', 'Check'),
       ('ab000000-0000-4000-8000-000000000051', 'ab000000-0000-4000-8000-000000000005', 30000.00, 3, 'down_payment', 'Cash')
     ) as p(pid, income_id, amount, days_ago, ptype, method)
     where p.income_id = c.id),
    actor, (today - c.days_ago)::timestamp at time zone 'Asia/Manila'
  from (values
    ('ab000000-0000-4000-8000-000000000001', 'JV Agustin Trucking', 'Tagoloan, Misamis Oriental', 'Boom Truck 10T (6 days)', 90000.00, 152),
    ('ab000000-0000-4000-8000-000000000002', 'Velez Construction', 'Pueblo de Oro, CDO', 'Backhoe Loader (15 days)', 180000.00, 102),
    ('ab000000-0000-4000-8000-000000000003', 'Mindanao Agri Supply', 'Iligan City', 'Dump Truck 6-wheeler (12 days)', 102000.00, 57),
    ('ab000000-0000-4000-8000-000000000004', 'Barangay Lumbia', 'Lumbia, CDO', 'Generator Set 45 kVA (1 month)', 96000.00, 27),
    ('ab000000-0000-4000-8000-000000000005', 'Northern Builders Corp.', 'Opol Highway', 'Manlift 12m (10 days)', 60000.00, 4)
  ) as c(id, client, location, service, total, days_ago)
  on conflict (id) do nothing;

  -- Rentals: expenses (CEO gets an unread notification for each via the existing trigger)
  insert into public.gmea_rental_expenses
    (id, rental_id, equipment_id, category_id, expense_date, description, supplier, invoice_number, amount,
     refunded_amount, vat_mode, vat_rate, method, notes, income_record_id, created_by, updated_by)
  select x.id::uuid, null, x.equipment_id::uuid, x.category_id, today - x.days_ago, x.description, x.supplier,
    x.invoice, x.amount, 0, 'off', 0, x.method, '', x.income_id, actor, actor
  from (values
    ('ac000000-0000-4000-8000-000000000001', 'a7000000-0000-4000-8000-000000000001', diesel, 148, 'Diesel for boom truck', 'Petron Tagoloan', 'OR-3301', 9800.00, 'Cash', 'ab000000-0000-4000-8000-000000000001'),
    ('ac000000-0000-4000-8000-000000000002', 'a7000000-0000-4000-8000-000000000001', driver, 140, 'Driver allowance (6 days)', 'R. Ladera', '', 4800.00, 'Cash', 'ab000000-0000-4000-8000-000000000001'),
    ('ac000000-0000-4000-8000-000000000003', 'a7000000-0000-4000-8000-000000000002', operator, 95, 'Backhoe operator (15 days)', 'J. Pacana', '', 15000.00, 'Cash', 'ab000000-0000-4000-8000-000000000002'),
    ('ac000000-0000-4000-8000-000000000004', 'a7000000-0000-4000-8000-000000000002', diesel, 90, 'Diesel for backhoe', 'Shell Carmen', 'OR-9912', 18400.00, 'Cash', 'ab000000-0000-4000-8000-000000000002'),
    ('ac000000-0000-4000-8000-000000000005', 'a7000000-0000-4000-8000-000000000003', diesel, 50, 'Diesel for dump truck', 'Caltex Iligan', 'OR-4120', 12600.00, 'Cash', 'ab000000-0000-4000-8000-000000000003'),
    ('ac000000-0000-4000-8000-000000000006', 'a7000000-0000-4000-8000-000000000004', maint, 28, 'Generator oil change and filters', 'Power Parts CDO', 'SI-2281', 3750.00, 'Cash', 'ab000000-0000-4000-8000-000000000004'),
    ('ac000000-0000-4000-8000-000000000007', 'a7000000-0000-4000-8000-000000000005', repair, 12, 'Manlift hydraulic hose replacement', 'Hydrotech Services', 'SI-1180', 14500.00, 'Bank transfer', null),
    ('ac000000-0000-4000-8000-000000000008', 'a7000000-0000-4000-8000-000000000003', coalesce(parts, maint), 8, 'Dump truck brake pads', 'Truck Parts Center', 'OR-6620', 5200.00, 'Cash', null),
    ('ac000000-0000-4000-8000-000000000009', 'a7000000-0000-4000-8000-000000000001', coalesce(fuel, diesel), 2, 'Gasoline for service vehicle', 'Petron Carmen', 'OR-3390', 2500.00, 'Cash', null)
  ) as x(id, equipment_id, category_id, days_ago, description, supplier, invoice, amount, method, income_id)
  on conflict (id) do nothing;

  raise notice 'GMEA demo seed done for account %', actor;
end
$seed$;

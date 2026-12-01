create extension if not exists pgcrypto;

create table if not exists users (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 2 and 80),
  email text not null unique check (email = lower(email) and char_length(email) between 3 and 254),
  password text,
  color text not null default '#087e7b',
  bio text not null default '',
  course_of_study text not null default '',
  faculty text not null default '',
  department text not null default '',
  level text not null default '',
  matriculation_number text not null default '',
  institution text not null default '',
  profile_image_path text,
  online boolean not null default false,
  theme text not null default 'dark' check (theme in ('dark', 'light')),
  push_sub jsonb default null,
  last_seen timestamptz default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table users add column if not exists course_of_study text not null default '';
alter table users add column if not exists faculty text not null default '';
alter table users add column if not exists department text not null default '';
alter table users add column if not exists level text not null default '';
alter table users add column if not exists matriculation_number text not null default '';
alter table users add column if not exists institution text not null default '';
alter table users add column if not exists profile_image_path text;

create table if not exists messages (
  id uuid primary key default gen_random_uuid(),
  room_id text not null,
  sender_id uuid references users(id) on delete cascade,
  sender_name text,
  sender_color text,
  text text not null default '',
  type text not null default 'text',
  file_url text,
  file_name text,
  file_size bigint,
  reactions jsonb not null default '{}'::jsonb,
  delivered_at timestamptz,
  read_by uuid[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table messages add column if not exists delivered_at timestamptz;
alter table messages add column if not exists read_by uuid[] not null default '{}';

create index if not exists idx_messages_room_id on messages(room_id);

create table if not exists status_updates (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id) on delete cascade,
  text text not null check (char_length(trim(text)) between 1 and 500),
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '24 hours')
);
create index if not exists idx_status_updates_expires_at on status_updates(expires_at);

create table if not exists community_posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id) on delete cascade,
  text text not null check (char_length(trim(text)) between 1 and 800),
  category text not null default 'Campus' check (category in ('Campus', 'Study resources', 'Questions', 'Wins')),
  created_at timestamptz not null default now()
);

create index if not exists idx_community_posts_created_at on community_posts(created_at desc);

create table if not exists community_post_comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references community_posts(id) on delete cascade,
  user_id uuid not null references users(id) on delete cascade,
  text text not null check (char_length(trim(text)) between 1 and 500),
  created_at timestamptz not null default now()
);

create index if not exists idx_community_post_comments_post_id on community_post_comments(post_id, created_at);

create table if not exists community_post_reactions (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references community_posts(id) on delete cascade,
  user_id uuid not null references users(id) on delete cascade,
  reaction text not null check (reaction in ('like', 'love', 'celebrate', 'insightful')),
  created_at timestamptz not null default now(),
  unique (post_id, user_id)
);

create index if not exists idx_community_post_reactions_post_id on community_post_reactions(post_id);

create table if not exists dms (
  id uuid primary key default gen_random_uuid(),
  members uuid[] not null default '{}',
  room_id text not null unique,
  last_msg text not null default '',
  last_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists cliques (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text not null default '',
  visibility text not null default 'private' check (visibility in ('private', 'public')),
  emoji text not null default 'users-round',
  color text not null default '#087e7b',
  members uuid[] not null default '{}',
  created_by uuid references users(id) on delete set null,
  last_msg text not null default '',
  last_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table cliques alter column emoji set default 'users-round';

alter table cliques add column if not exists description text not null default '';
alter table cliques add column if not exists visibility text not null default 'private';
alter table cliques drop constraint if exists cliques_visibility_check;
alter table cliques add constraint cliques_visibility_check check (visibility in ('private', 'public'));
create index if not exists idx_cliques_visibility on cliques(visibility);

create table if not exists clique_join_requests (
  id uuid primary key default gen_random_uuid(),
  clique_id uuid not null references cliques(id) on delete cascade,
  user_id uuid not null references users(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending', 'approved', 'declined')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (clique_id, user_id)
);

create index if not exists idx_clique_join_requests_status on clique_join_requests(status, created_at desc);
create table if not exists clique_pins (
  id uuid primary key default gen_random_uuid(),
  clique_id uuid not null references cliques(id) on delete cascade,
  message_id uuid not null references messages(id) on delete cascade,
  pinned_by uuid not null references users(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (clique_id, message_id)
);

create index if not exists idx_clique_pins_clique_id on clique_pins(clique_id, created_at desc);

create table if not exists homework (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id) on delete cascade,
  course_id uuid,
  title text not null,
  subject text not null default '',
  due_date timestamptz,
  priority text not null default 'medium',
  done boolean not null default false,
  notes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table homework add column if not exists course_id uuid;

create table if not exists pomodoros (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id) on delete cascade,
  sessions_today integer not null default 0,
  total_sessions integer not null default 0,
  date text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists idx_pomodoros_user_date on pomodoros(user_id, date);

create table if not exists courses (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 1 and 100),
  code text not null default '',
  description text not null default '',
  owner_id uuid not null references users(id) on delete cascade,
  members uuid[] not null default '{}',
  room_id text not null unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_courses_members on courses using gin (members);

alter table homework
  drop constraint if exists homework_course_id_fkey,
  add constraint homework_course_id_fkey foreign key (course_id) references courses(id) on delete cascade;

create table if not exists course_notes (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references courses(id) on delete cascade,
  user_id uuid not null references users(id) on delete cascade,
  title text not null check (char_length(trim(title)) between 1 and 160),
  content text not null check (char_length(trim(content)) between 1 and 20000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_course_notes_course_id on course_notes(course_id);

create table if not exists course_files (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references courses(id) on delete cascade,
  uploaded_by uuid not null references users(id) on delete cascade,
  name text not null,
  storage_path text not null unique,
  mime_type text not null default 'application/octet-stream',
  size bigint not null default 0,
  created_at timestamptz not null default now()
);

create index if not exists idx_course_files_course_id on course_files(course_id);
create table if not exists course_file_folders (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references courses(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 80),
  created_by uuid not null references users(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(course_id, name)
);
alter table course_files add column if not exists folder_id uuid references course_file_folders(id) on delete set null;
create index if not exists idx_course_file_folders_course_id on course_file_folders(course_id);
create index if not exists idx_course_files_folder_id on course_files(folder_id);

create table if not exists pending_uploads (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id) on delete cascade,
  purpose text not null check (purpose in ('chat', 'course')),
  bucket text not null check (bucket in ('chat-files', 'course-files')),
  storage_path text not null unique,
  original_name text not null,
  expected_size bigint not null check (expected_size > 0),
  course_id uuid references courses(id) on delete cascade,
  folder_id uuid references course_file_folders(id) on delete set null,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '30 minutes')
);

create index if not exists idx_pending_uploads_user_expires on pending_uploads(user_id, expires_at);
insert into storage.buckets (id, name, public, file_size_limit)
values ('course-files', 'course-files', false, 26214400)
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit;
insert into storage.buckets (id, name, public, file_size_limit)
values ('chat-files', 'chat-files', false, 10485760)
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit;
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('profile-images', 'profile-images', false, 409600, array['image/webp'])
on conflict (id) do update set
  public = false,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- The backend uses the Supabase service-role key, so direct public API access
-- must be denied. Service-role requests continue to work because they bypass RLS.
alter table users enable row level security;
alter table messages enable row level security;
alter table dms enable row level security;
alter table cliques enable row level security;
alter table clique_join_requests enable row level security;
alter table clique_pins enable row level security;
alter table homework enable row level security;
alter table pomodoros enable row level security;
alter table courses enable row level security;
alter table course_notes enable row level security;
alter table course_files enable row level security;
alter table course_file_folders enable row level security;
alter table pending_uploads enable row level security;
alter table users alter column password drop not null;

create or replace function public.is_room_member(p_room_id text, p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select p_user_id = auth.uid() and exists (
    select 1 from dms where room_id = p_room_id and p_user_id = any(members)
    union all
    select 1 from cliques where id::text = p_room_id and p_user_id = any(members)
    union all
    select 1 from courses where room_id = p_room_id and p_user_id = any(members)
  );
$$;

revoke all on function public.is_room_member(text, uuid) from public;
grant execute on function public.is_room_member(text, uuid) to authenticated;

drop policy if exists "Klasora members can receive private room events" on realtime.messages;
create policy "Klasora members can receive private room events"
on realtime.messages for select to authenticated
using (
  split_part(realtime.topic(), ':', 1) = 'room'
  and realtime.messages.extension in ('broadcast', 'presence')
  and public.is_room_member(split_part(realtime.topic(), ':', 2), auth.uid())
);

drop policy if exists "Klasora members can publish private room events" on realtime.messages;
create policy "Klasora members can publish private room events"
on realtime.messages for insert to authenticated
with check (
  split_part(realtime.topic(), ':', 1) = 'room'
  and public.is_room_member(split_part(realtime.topic(), ':', 2), auth.uid())
  and (
    realtime.messages.extension = 'presence'
    or (
      realtime.messages.extension = 'broadcast'
      and realtime.messages.payload->>'event' in (
        'typing', 'call_offer', 'call_answer', 'call_ice', 'call_end', 'call_reject'
      )
    )
  )
);

drop policy if exists "Authenticated users can receive community events" on realtime.messages;
create policy "Authenticated users can receive community events"
on realtime.messages for select to authenticated
using (
  realtime.topic() = 'app:global'
  and realtime.messages.extension = 'broadcast'
);

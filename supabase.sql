
-- 任务星球数据库结构

create extension if not exists pgcrypto;

-- 用户资料表
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text,
  balance numeric(12,2) not null default 0,
  created_at timestamptz default now()
);

-- 任务表
create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  category text,
  reward numeric(12,2) not null default 0,
  total_slots integer not null default 0,
  status text not null default 'active',
  created_at timestamptz default now()
);

-- 用户任务记录表
create table if not exists public.task_submissions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id),
  task_id uuid references public.tasks(id),
  status text not null default 'pending',
  created_at timestamptz default now()
);

-- 奖励记录表
create table if not exists public.reward_records (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id),
  amount numeric(12,2) not null,
  description text,
  created_at timestamptz default now()
);

-- 开启行级安全
alter table public.profiles enable row level security;
alter table public.tasks enable row level security;
alter table public.task_submissions enable row level security;
alter table public.reward_records enable row level security;

-- 任务允许所有人查看
create policy "Anyone can view active tasks"
on public.tasks for select
using (status = 'active');

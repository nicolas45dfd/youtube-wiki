-- YouTube Wiki: tabele pentru articole și comunitate.
-- Rulează numai dacă aceste tabele NU există deja. Nu șterge date existente.
create table if not exists public.wiki_articles (
 id uuid primary key default gen_random_uuid(),
 title text not null,
 image_url text,
 beginning text,
 viral text,
 fall text,
 present text,
 created_at timestamptz not null default now()
);
create table if not exists public.community_posts (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 content text not null,
 created_at timestamptz not null default now()
);
create table if not exists public.community_comments (
 id uuid primary key default gen_random_uuid(),
 post_id uuid not null references public.community_posts(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 content text not null,
 created_at timestamptz not null default now()
);
create table if not exists public.community_likes (
 id uuid primary key default gen_random_uuid(),
 post_id uuid not null references public.community_posts(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz not null default now(),
 unique(post_id,user_id)
);
alter table public.wiki_articles enable row level security;
alter table public.community_posts enable row level security;
alter table public.community_comments enable row level security;
alter table public.community_likes enable row level security;
drop policy if exists articles_read_authenticated on public.wiki_articles;
create policy articles_read_authenticated on public.wiki_articles for select to authenticated using(true);
drop policy if exists articles_manage_staff on public.wiki_articles;
create policy articles_manage_staff on public.wiki_articles for all to authenticated
using(public.current_user_role() in ('OWNER','ADMIN'))
with check(public.current_user_role() in ('OWNER','ADMIN'));
drop policy if exists posts_read_authenticated on public.community_posts;
create policy posts_read_authenticated on public.community_posts for select to authenticated using(true);
drop policy if exists posts_publish_staff on public.community_posts;
create policy posts_publish_staff on public.community_posts for insert to authenticated
with check(user_id=auth.uid() and public.current_user_role() in ('OWNER','ADMIN','STAFF'));
drop policy if exists posts_delete_moderators on public.community_posts;
create policy posts_delete_moderators on public.community_posts for delete to authenticated
using(public.current_user_role() in ('OWNER','ADMIN','STAFF'));
drop policy if exists comments_read_authenticated on public.community_comments;
create policy comments_read_authenticated on public.community_comments for select to authenticated using(true);
drop policy if exists comments_add_self on public.community_comments;
create policy comments_add_self on public.community_comments for insert to authenticated with check(user_id=auth.uid());
drop policy if exists comments_delete_self_or_mod on public.community_comments;
create policy comments_delete_self_or_mod on public.community_comments for delete to authenticated
using(user_id=auth.uid() or public.current_user_role() in ('OWNER','ADMIN','STAFF'));
drop policy if exists likes_read_authenticated on public.community_likes;
create policy likes_read_authenticated on public.community_likes for select to authenticated using(true);
drop policy if exists likes_add_self on public.community_likes;
create policy likes_add_self on public.community_likes for insert to authenticated with check(user_id=auth.uid());
drop policy if exists likes_remove_self on public.community_likes;
create policy likes_remove_self on public.community_likes for delete to authenticated using(user_id=auth.uid());
grant select,insert,delete on public.wiki_articles, public.community_posts, public.community_comments, public.community_likes to authenticated;

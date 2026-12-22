-- Optional: puts ten original memes on the site so it is not empty.
-- Run it in the Supabase SQL Editor after the pull request is merged. Safe to run twice.
insert into public.posts (title, media_url, type, sport, competition, source) values
  ('Going to the gym? Substituted.', 'https://krom00xdev.github.io/memearena/memes/substitution.jpg', 'image', 'football', 'Global', 'SPORTBANTER'),
  ('When she says "I''m fine"', 'https://krom00xdev.github.io/memearena/memes/var-check.jpg', 'image', 'football', 'Global', 'SPORTBANTER'),
  ('My weekend plans vs Monday', 'https://krom00xdev.github.io/memearena/memes/wrong-way.jpg', 'image', 'football', 'Global', 'SPORTBANTER'),
  ('Said "it''s only a game"', 'https://krom00xdev.github.io/memearena/memes/red-card.jpg', 'image', 'football', 'Global', 'SPORTBANTER'),
  ('A tour of our trophies', 'https://krom00xdev.github.io/memearena/memes/trophy-cabinet.jpg', 'image', 'football', 'Global', 'SPORTBANTER'),
  ('We lost 6-0 but the boys gave everything', 'https://krom00xdev.github.io/memearena/memes/press-conference.jpg', 'image', 'football', 'Global', 'SPORTBANTER'),
  ('Still waiting for the group chat to reply', 'https://krom00xdev.github.io/memearena/memes/on-the-bench.jpg', 'image', 'football', 'Global', 'SPORTBANTER'),
  ('My salary vs the rent', 'https://krom00xdev.github.io/memearena/memes/airball.jpg', 'image', 'basketball', 'Global', 'SPORTBANTER'),
  ('Sunday 7, me 0', 'https://krom00xdev.github.io/memearena/memes/final-score.jpg', 'image', 'football', 'Global', 'SPORTBANTER'),
  ('Protecting my sleep from one more episode', 'https://krom00xdev.github.io/memearena/memes/free-kick-wall.jpg', 'image', 'football', 'Global', 'SPORTBANTER')
on conflict (media_url) do nothing;

select count(*) || ' posts on the site' as result from public.posts;

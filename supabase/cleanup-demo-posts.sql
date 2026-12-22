-- Optional. Removes the three demo posts the old fetcher kept re-adding, and
-- renames the old "soccer" label to "football" so the sport filter finds those posts.
-- Run it after the new fetch_memes.js is merged in the sportsmem repo.
begin;
delete from public.posts where media_url in (
  'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
  'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
  'https://media.giphy.com/media/3oKIPnAiaMCws8nOsE/giphy.gif'
);
update public.posts set sport = 'football' where sport = 'soccer';
commit;

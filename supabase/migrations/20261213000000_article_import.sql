-- Article import: web articles and pasted text go through the video import pipeline.
-- "article" rows keep the link and get the page's text in `transcript`; "text" rows start with
-- the pasted text already in `transcript`.
alter table video_imports drop constraint if exists video_imports_platform_check;
alter table video_imports
  add constraint video_imports_platform_check
  check (platform in ('tiktok', 'instagram', 'upload', 'article', 'text', 'other'));

-- Places added from an article or pasted text.
alter type place_source add value if not exists 'article';

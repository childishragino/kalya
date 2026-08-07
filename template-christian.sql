-- ---------------------------------------------------------------------------
-- Kalya starter events: Christian wedding
-- Run AFTER schema.sql, INSTEAD of any other template file. Pick only one.
-- Nothing is permanent: rename, reorder, add or delete any of these in the
-- app under Events -> Manage.
-- ---------------------------------------------------------------------------

-- Clear the events that schema.sql seeded. Tasks are kept; they simply lose
-- their event tag (wp_items.event_id is ON DELETE SET NULL).
delete from wp_events;

insert into wp_events (slug, name, icon, sort_order) values ('engagement-party', 'Engagement Party', 'heart', 10);
insert into wp_events (slug, name, icon, sort_order) values ('bridal-shower', 'Bridal Shower', 'gift', 20);
insert into wp_events (slug, name, icon, sort_order) values ('wedding', 'Wedding', 'rings', 30);
insert into wp_events (slug, name, icon, sort_order) values ('reception', 'Reception', 'glass', 40);

-- Add the trip legs too, if people are travelling to the wedding:
-- insert into wp_events (slug,name,icon,sort_order) values ('journey-there','Journey There','plane',5);
-- insert into wp_events (slug,name,icon,sort_order) values ('return-journey','Return Journey','suitcase',99);

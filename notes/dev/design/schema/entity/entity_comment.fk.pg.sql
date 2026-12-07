-- Root schema composition only: attach domain foreign keys after their tables exist.
alter table entity_comment
  add constraint entity_comment_hub_item_fk foreign key (hub_item_id) references hub_item (id) on delete cascade;

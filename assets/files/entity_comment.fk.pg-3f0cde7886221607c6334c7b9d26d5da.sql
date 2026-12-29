-- Root schema composition only: attach domain foreign keys after their tables exist.
alter table entity_comment
  add constraint entity_comment_hub_item_fk foreign key (hub_item_id) references hub_item (id) on delete cascade,
  add constraint entity_comment_case_fk foreign key (tid, case_id) references cases (tid, id),
  add constraint entity_comment_project_fk foreign key (tid, project_id) references project (tid, id);

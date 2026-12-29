-- Attach the Case-specific constraints after both modules are loaded.
alter table entity_attachment
  add constraint entity_attachment_case_fk foreign key (tid, case_id) references cases (tid, id);

alter table entity_activity
  add constraint entity_activity_case_fk foreign key (tid, case_id) references cases (tid, id);

alter table entity_link
  add constraint entity_link_from_case_fk foreign key (tid, from_case_id) references cases (tid, id),
  add constraint entity_link_to_case_fk foreign key (tid, to_case_id) references cases (tid, id);

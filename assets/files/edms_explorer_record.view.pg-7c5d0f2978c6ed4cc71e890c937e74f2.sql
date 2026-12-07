-- Read projection for archive browsing; caller authorization is enforced separately.
create or replace view edms_explorer_record with (security_invoker = true) as
select record.tid,
       record.id,
       record.catalog_id,
       record.parent_id,
       record.record_level,
       record.reference_code,
       record.fonds_code,
       record.category_code,
       record.year,
       record.title,
       record.responsible_party,
       record.document_number,
       record.date_text,
       record.start_date,
       record.end_date,
       record.visibility,
       record.access_status,
       record.security_classification,
       record.revision
from edms_record as record
join edms_catalog as catalog on (catalog.tid, catalog.id) = (record.tid, record.catalog_id)
left join edms_record as parent on (parent.tid, parent.id) = (record.tid, record.parent_id)
where record.state = 'Filed' and record.deleted_at is null
  and record.access_status in ('Open', 'Controlled')
  and catalog.state = 'Active' and catalog.deleted_at is null
  and (record.parent_id is null or (
    parent.state = 'Filed' and parent.deleted_at is null and parent.access_status in ('Open', 'Controlled')
  ));

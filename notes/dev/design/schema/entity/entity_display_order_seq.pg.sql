-- Allocate sparse initial display_order values (step 100); callers may insert fractional values between neighbors
create sequence if not exists entity_display_order_seq
  as bigint
  start with 100
  increment by 100
  maxvalue 9007199254740900
  no cycle;

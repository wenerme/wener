export interface MixinContext extends Record<string, unknown> {
  flags: string[];
  includes: string[];
  excludes: string[];
  has: (name: string | string[], def?: boolean) => boolean;
  include: (name: string | string[], def?: boolean) => boolean;
  need: (name: string, def?: boolean) => boolean;
}

export type ColumnDef = [name: string, type: string, rest?: string];
export type MixinRenderer = (it: MixinContext) => Array<ColumnDef | string>;

function formatColumns(items: Array<ColumnDef | string>): string[] {
  const cols = items.filter((item): item is ColumnDef => Array.isArray(item));
  const nameWidth = cols.reduce((max, [name]) => Math.max(max, name.length), 0);
  const typeWidth = cols.reduce((max, [, type, rest]) => (rest ? Math.max(max, type.length) : max), 0);

  return items.map((item) => {
    if (typeof item === 'string') return item;
    const [name, type, rest] = item;
    if (!rest) {
      return `${name.padEnd(nameWidth)} ${type},`;
    }
    return `${name.padEnd(nameWidth)} ${type.padEnd(typeWidth)} ${rest},`;
  });
}

function parseValues(val: unknown, fallback: string[]): string[] {
  if (Array.isArray(val)) return val.map(String).filter(Boolean);
  if (typeof val === 'string') return val.split(/[|,]/).map((s) => s.trim()).filter(Boolean);
  return fallback;
}

function sqlIn(values: string[]): string {
  return values.map((v) => `'${v.replace(/'/g, "''")}'`).join(', ');
}

const STATE_FLAGS = new Set(['state_meta', 'status', 'status_user', 'check']);
const STATUS_FLAGS = new Set(['reason', 'changed_at', 'changed_by', 'meta', 'check', 'nullable']);
const VISIBILITY_FLAGS = new Set(['sensitivity', 'check']);
const SENSITIVITY_CHECK = "check (sensitivity in ('Public', 'Internal', 'Confidential', 'Restricted'))";
const OWNER_TARGETS: { type: string; flag: string; column: string; table?: string }[] = [
  { type: 'User', flag: 'user', column: 'owner_user_id', table: 'users' },
  { type: 'Team', flag: 'team', column: 'owner_team_id', table: 'team' },
  { type: 'ServiceAccount', flag: 'service_account', column: 'owner_service_account_id', table: 'service_account' },
];
const OWNER_FLAGS = new Set(['required', 'generated', ...OWNER_TARGETS.map(({ flag }) => flag)]);

function resolveEnumSpec(
  it: MixinContext,
  colName: string,
  modifierFlags: Set<string>,
  fallbackDefault: string,
  fallbackValues: string[],
): { def: string; values?: string[] } {
  const positional = it.flags.filter((f) => !modifierFlags.has(f));
  const explicitValues = it.values !== undefined ? parseValues(it.values, []) : positional;
  const hasExplicit = explicitValues.length > 0;
  const values = hasExplicit ? explicitValues : fallbackValues;
  const def = typeof it.default === 'string' && it.default ? it.default : (values[0] ?? fallbackDefault);

  if (!it.include('check', true)) {
    return { def };
  }
  if (hasExplicit && !values.includes(def)) {
    throw new Error(`${colName} default "${def}" is not in allowed values: ${values.join(', ')}`);
  }
  if (!hasExplicit && !values.includes(def)) {
    return { def };
  }
  return { def, values };
}

export const COMMON_FIELDS: Record<string, ColumnDef> = {
  uid: ['uid', 'uuid', 'not null default gen_random_uuid() unique'],
  tid: ['tid', 'text', 'not null default current_tenant_id()'],
  eid: ['eid', 'text'],
  cid: ['cid', 'text'],
  rid: ['rid', 'text'],
  key: ['key', 'text', 'not null'],
  slug: ['slug', 'text', 'not null'],
  code: ['code', 'text'],
  version: ['version', 'text', "not null default '0.0.0'"],
  title: ['title', 'text', "not null default ''"],
  summary: ['summary', 'text'],
  description: ['description', 'text'],
  notes: ['notes', 'text'],
  tags: ['tags', 'text[]', "not null default '{}'"],
  revision: ['revision', 'bigint', 'not null default 1'],
  metadata: ['metadata', 'jsonb', "not null default '{}'::jsonb"],
  raw: ['raw', 'jsonb'],
  managed_by: ['managed_by', 'text'],
  pinned_at: ['pinned_at', 'timestamptz'],
  display_order: ['display_order', 'double precision', "not null default nextval('entity_display_order_seq')"],
  parent_id: ['parent_id', 'text'],
  entity_type: ['entity_type', 'text', 'not null'],
  entity_id: ['entity_id', 'text', 'not null'],
  sensitivity: ['sensitivity', 'text', SENSITIVITY_CHECK],
};

export const MIXINS: Record<string, MixinRenderer> = {
  fields(it) {
    const names = it.flags.length > 0 ? it.flags : it.includes;
    if (names.length === 0) {
      throw new Error(`include(fields, ...) requires at least one field. Available: ${Object.keys(COMMON_FIELDS).sort().join(', ')}`);
    }
    const cols: ColumnDef[] = [];
    for (const name of names) {
      const def = COMMON_FIELDS[name];
      if (!def) {
        throw new Error(`Unknown common field "${name}". Available: ${Object.keys(COMMON_FIELDS).sort().join(', ')}`);
      }
      cols.push(def);
    }
    return cols;
  },

  id(it) {
    const prefix = typeof it.prefix === 'string' && it.prefix ? it.prefix : 'ent';
    const hasTid = it.need('tid', false);
    const cols: ColumnDef[] = [['id', 'text', `primary key default gen_type_id('${prefix}')`]];
    if (it.include('uid', true)) {
      const uidFn = it.uid === 'v7' || it.need('uid_v7', false) ? 'uuidv7()' : 'gen_random_uuid()';
      cols.push(['uid', 'uuid', `not null default ${uidFn} unique`]);
    }
    if (hasTid) {
      const tidNullability = it.include('tid_required', true) ? 'not null default current_tenant_id()' : '';
      const tidRef = it.include('tid_fk', true) ? 'references tenant (id) on delete cascade' : '';
      cols.push(['tid', 'text', [tidNullability, tidRef].filter(Boolean).join(' ')]);
    }
    if (it.need('sid', false)) {
      const seq = typeof it.seq === 'string' ? it.seq : prefix;
      cols.push(['sid', 'bigint', `not null default next_sid('${seq}')`]);
    }
    if (it.need('eid', false)) {
      cols.push(['eid', 'text', hasTid ? undefined : 'unique']);
    }
    if (it.need('vendor', false)) {
      cols.push(['cid', 'text'], ['rid', 'text']);
    }
    return cols;
  },

  idempotency(it) {
    const constraints: string[] = [];
    if (it.need('required', false)) constraints.push('not null');
    if (it.need('unique', false)) constraints.push('unique');
    return [['idempotency_key', 'text', constraints.join(' ')]];
  },

  schedule(it) {
    const timezone = typeof it.timezone === 'string' && it.timezone ? it.timezone : 'UTC';
    const strict = it.include('strict', true);
    const cols: Array<ColumnDef | string> = [
      ['kind', 'text', "not null check (kind in ('Once', 'Interval', 'Cron', 'RRule'))"],
      ['run_at', 'timestamptz'],
      ['interval_seconds', 'integer', 'check (interval_seconds > 0)'],
      ['anchor_at', 'timestamptz'],
      ['cron', 'text', strict ? "check (btrim(cron) <> '')" : undefined],
      ['rrule', 'text', strict ? "check (btrim(rrule) <> '')" : undefined],
    ];
    if (it.need('exdates', false)) {
      cols.push(['exdates', 'timestamptz[]', "not null default '{}'"]);
    }
    cols.push(['timezone', 'text', `not null default ${sqlIn([timezone])}${strict ? ' check (check_timezone(timezone))' : ''}`]);
    if (strict) {
      cols.push(
        "check ((kind = 'Once') = (run_at is not null)),",
        "check ((kind = 'Interval') = (interval_seconds is not null)),",
        "check ((kind in ('Interval', 'RRule')) = (anchor_at is not null)),",
        "check ((kind = 'Cron') = (cron is not null)),",
        "check ((kind = 'RRule') = (rrule is not null)),",
      );
    }
    return cols;
  },

  error() {
    return [
      ['error_code', 'text'],
      ['error_type', 'text'],
      ['error_message', 'text'],
    ];
  },

  content(it) {
    const formatValues = it.values !== undefined ? parseValues(it.values, []) : [];
    const formatDef = typeof it.default === 'string' && it.default ? it.default : 'PlainText';
    const formatCheck = it.include('check', true) && formatValues.length > 0
      ? ` check (format in (${sqlIn(formatValues)}))`
      : '';
    const cols: Array<ColumnDef | string> = [
      ['format', 'text', `not null default '${formatDef}'${formatCheck}`],
      ['text', 'text'],
    ];
    const valueCols = ['text'];
    if (it.include('markdown', true)) {
      cols.push(['markdown', 'text']);
      valueCols.push('markdown');
    }
    if (it.include('html', true)) {
      cols.push(['html', 'text']);
      valueCols.push('html');
    }
    if (it.include('content', true) && it.include('json', true)) {
      cols.push(['content', 'jsonb']);
      valueCols.push('content');
    }
    if (it.need('required', false)) {
      cols.push(`check (${valueCols.map((col) => `${col} is not null`).join(' or ')}),`);
    }
    return cols;
  },

  timestamps(it) {
    const cols: ColumnDef[] = [
      ['created_at', 'timestamptz', 'not null default current_timestamp'],
      ['updated_at', 'timestamptz', 'not null default current_timestamp'],
    ];
    if (it.include('soft_delete', true)) {
      cols.push(['deleted_at', 'timestamptz']);
    }
    return cols;
  },

  audit(it) {
    const hasUser = it.need('user', false) || it.need('actor', false);
    const hasUpdate = it.include('update', true);
    const hasDelete = it.include('delete', true) && it.include('soft_delete', true);
    const hasTime = it.include('time', true) && it.include('timestamps', true);

    const cols: ColumnDef[] = [];
    if (hasUser) {
      cols.push(['created_by_id', 'text']);
      if (hasUpdate) cols.push(['updated_by_id', 'text']);
      if (hasDelete) cols.push(['deleted_by_id', 'text']);
    }
    if (hasTime) {
      cols.push(['created_at', 'timestamptz', 'not null default current_timestamp']);
      if (hasUpdate) cols.push(['updated_at', 'timestamptz', 'not null default current_timestamp']);
      if (hasDelete) cols.push(['deleted_at', 'timestamptz']);
    }
    return cols;
  },

  extensible() {
    return [
      ['attributes', 'jsonb', "not null default '{}'::jsonb"],
      ['properties', 'jsonb', "not null default '{}'::jsonb"],
      ['extensions', 'jsonb', "not null default '{}'::jsonb"],
    ];
  },

  meta(it) {
    const cols: ColumnDef[] = [];
    if (it.need('metadata', false)) {
      cols.push(['metadata', 'jsonb', "not null default '{}'::jsonb"]);
    }
    if (it.include('extensible', true)) {
      cols.push(
        ['attributes', 'jsonb', "not null default '{}'::jsonb"],
        ['properties', 'jsonb', "not null default '{}'::jsonb"],
        ['extensions', 'jsonb', "not null default '{}'::jsonb"],
      );
    }
    if (it.need('raw', false)) {
      cols.push(['raw', 'jsonb']);
    }
    return cols;
  },

  user(it) {
    const required = it.include('required', true);
    const onDelete = typeof it.on_delete === 'string' ? it.on_delete : 'cascade';
    const constraint = `${required ? 'not null ' : ''}references users (id) on delete ${onDelete}`;
    return [['user_id', 'text', constraint]];
  },

  entity(it) {
    const required = it.need('required', false) ? 'not null' : '';
    const positional = it.flags.filter((flag) => flag !== 'required' && flag !== 'check');
    const types = parseValues(it.values, positional);
    const typeCheck = it.include('check', true) && types.length > 0
      ? `check (entity_type in (${sqlIn(types)}))`
      : '';
    return [
      ['entity_type', 'text', [required, typeCheck].filter(Boolean).join(' ')],
      ['entity_id', 'text', required],
    ];
  },

  customer(it) {
    const req = it.need('required', false) ? 'not null' : undefined;
    const cols: ColumnDef[] = [
      ['customer_type', 'text', req ? `${req} check (customer_type in ('Account', 'Contact'))` : "check (customer_type in ('Account', 'Contact'))"],
      ['customer_id', 'text', req],
    ];
    if (it.include('generated', true)) {
      cols.push(
        [
          'account_id',
          'text',
          "generated always as (case when customer_type = 'Account' then customer_id end) stored references crm_account (id)",
        ],
        [
          'contact_id',
          'text',
          "generated always as (case when customer_type = 'Contact' then customer_id end) stored references crm_contact (id)",
        ],
      );
    }
    return cols;
  },

  owner(it) {
    const positional = it.flags.filter((flag) => !OWNER_FLAGS.has(flag));
    const values = it.values;
    if (values !== undefined && positional.length > 0) {
      throw new Error('include(owner) expects positional owner types or values="User|Team", one form at a time');
    }
    if (Array.isArray(values) && values.some((value) => typeof value !== 'string' || value.trim() === '')) {
      throw new Error('include(owner) values must contain only non-empty owner type strings');
    }
    const types = values === undefined
      ? (positional.length > 0 ? positional : OWNER_TARGETS.map(({ type }) => type))
      : parseValues(values, []).map((type) => type.trim());
    if (types.length === 0) throw new Error('include(owner) requires at least one allowed owner type');

    const required = it.need('required', false);
    const typeCheck = `check (owner_type in (${sqlIn(types)}))`;
    const cols: Array<ColumnDef | string> = [
      ['owner_type', 'text', required ? `not null ${typeCheck}` : typeCheck],
      ['owner_id', 'text', required ? 'not null' : undefined],
    ];
    const generated = it.need('generated', false);
    for (const { type, flag, column, table } of OWNER_TARGETS) {
      if (!types.includes(type) || !it.need(flag, generated)) continue;
      const reference = table ? ` references ${table} (id)` : '';
      const expression = `case when owner_type = ${sqlIn([type])} then owner_id end`;
      cols.push([column, 'text', `generated always as (${expression}) stored${reference}`]);
    }
    if (!required) cols.push('check ((owner_type is null) = (owner_id is null)),');
    return cols;
  },

  visibility(it) {
    const { def, values } = resolveEnumSpec(it, 'visibility', VISIBILITY_FLAGS, 'Private', [
      'Private',
      'Internal',
      'Public',
    ]);
    const checkClause = values ? ` check (visibility in (${sqlIn(values)}))` : '';
    const cols: ColumnDef[] = [['visibility', 'text', `not null default '${def}'${checkClause}`]];
    if (it.need('sensitivity', false)) {
      const sDef = typeof it.sensitivity_default === 'string' ? it.sensitivity_default : 'Internal';
      const sCheck = it.include('check', true) ? ` ${SENSITIVITY_CHECK}` : '';
      cols.push(['sensitivity', 'text', `not null default ${sqlIn([sDef])}${sCheck}`]);
    }
    return cols;
  },

  state(it) {
    const { def, values } = resolveEnumSpec(it, 'state', STATE_FLAGS, 'Active', ['Active', 'Disabled', 'Archived']);
    const checkClause = values ? ` check (state in (${sqlIn(values)}))` : '';
    const cols: ColumnDef[] = [['state', 'text', `not null default '${def}'${checkClause}`]];
    if (it.need('state_meta', false)) {
      cols.push(
        ['state_changed_at', 'timestamptz', 'not null default current_timestamp'],
        ['state_reason', 'text'],
      );
    }
    if (it.need('status', false)) {
      const statusValues = it.status_values !== undefined ? parseValues(it.status_values, []) : undefined;
      const statusDef = typeof it.status_default === 'string' ? it.status_default : statusValues?.[0];
      const statusParts: string[] = [];
      if (statusDef) statusParts.push(`not null default '${statusDef}'`);
      if (statusValues && statusValues.length > 0 && it.include('check', true)) {
        statusParts.push(`check (status in (${sqlIn(statusValues)}))`);
      }
      cols.push(
        ['status', 'text', statusParts.length ? statusParts.join(' ') : undefined],
        ['status_reason', 'text'],
        ['status_changed_at', 'timestamptz'],
      );
      if (it.include('status_user', true)) {
        cols.push(['status_changed_by_id', 'text']);
      }
    }
    return cols;
  },

  status(it) {
    const positional = it.flags.filter((f) => !STATUS_FLAGS.has(f));
    const values = it.values !== undefined ? parseValues(it.values, []) : positional;
    const nullable = it.need('nullable', false);
    const hasCheck = it.include('check', true) && values.length > 0;
    const def = typeof it.default === 'string' && it.default ? it.default : (!nullable ? values[0] : undefined);

    if (def && hasCheck && !values.includes(def)) {
      throw new Error(`status default "${def}" is not in allowed values: ${values.join(', ')}`);
    }

    const parts: string[] = [];
    if (!nullable) parts.push('not null');
    if (def) parts.push(`default '${def}'`);
    if (hasCheck) parts.push(`check (status in (${sqlIn(values)}))`);

    const cols: ColumnDef[] = [['status', 'text', parts.length ? parts.join(' ') : undefined]];
    if (it.need('meta', false) || it.need('reason', false)) {
      cols.push(['status_reason', 'text']);
    }
    if (it.need('meta', false) || it.need('changed_at', false)) {
      cols.push(['status_changed_at', 'timestamptz']);
    }
    if (it.need('meta', false) || it.need('changed_by', false)) {
      cols.push(['status_changed_by_id', 'text']);
    }
    return cols;
  },

  constraints(it) {
    const hasTid = it.need('tid', false);
    const lines: string[] = [];
    if (it.need('eid', false)) {
      lines.push(hasTid ? 'unique (tid, eid),' : 'unique (eid),');
    }
    if (it.need('vendor', false)) {
      lines.push(hasTid ? 'unique (tid, cid, rid),' : 'unique (cid, rid),');
    }
    if (it.need('entity', false)) {
      lines.push(hasTid ? 'unique (tid, entity_type, entity_id),' : 'unique (entity_type, entity_id),');
    }
    if (lines.length === 0) {
      throw new Error('include(constraints, ...) requires at least one flag: vendor, eid, entity (optional: tid)');
    }
    return lines;
  },

  vendor() {
    return [
      ['cid', 'text'],
      ['rid', 'text'],
    ];
  },

  import(it) {
    const cols: ColumnDef[] = [];
    if (it.need('source', false)) {
      cols.push(['source_type', 'text'], ['source_id', 'text']);
    }
    if (it.need('batch', false)) {
      cols.push(['import_batch_id', 'text'], ['imported_by_id', 'text']);
    }
    if (it.include('imported', true)) {
      cols.push(['imported_at', 'timestamptz']);
    }
    if (it.need('sync', false)) {
      cols.push(['synced_at', 'timestamptz']);
    }
    if (it.include('created', true)) {
      cols.push(['source_created_at', 'timestamptz']);
    }
    if (it.include('updated', true)) {
      cols.push(['source_updated_at', 'timestamptz']);
    }
    if (it.include('deleted', true)) {
      cols.push(['source_deleted_at', 'timestamptz']);
    }
    return cols;
  },

  order(it) {
    const colType = typeof it.type === 'string' ? it.type : 'double precision';
    const defExpr = it.default !== undefined ? String(it.default) : "nextval('entity_display_order_seq')";
    const cols: ColumnDef[] = [['display_order', colType, `not null default ${defExpr}`]];
    if (it.need('pinned', false)) {
      cols.push(['pinned_at', 'timestamptz']);
    }
    return cols;
  },
};

export function renderMixin(name: string, ctx: MixinContext): string {
  const renderer = MIXINS[name];
  if (!renderer) {
    throw new Error(`Unknown mixin "${name}". Available: ${Object.keys(MIXINS).sort().join(', ')}`);
  }
  return formatColumns(renderer(ctx)).join('\n');
}

export function listMixins(): string[] {
  return Object.keys(MIXINS).sort();
}

export function listCommonFields(): string[] {
  return Object.keys(COMMON_FIELDS).sort();
}

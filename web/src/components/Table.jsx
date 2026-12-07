import { useMemo, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { EmptyState } from './EmptyState';

const cmp = (a, b) => {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  if (typeof a === 'number' && typeof b === 'number') return a - b;
  return String(a).localeCompare(String(b), undefined, { sensitivity: 'base', numeric: true });
};

// Desktop: a real table. Below 640px CSS turns rows into stacked cards using data-label.
// A column with `sortValue: (row) => value` gets a clickable header: ascending, descending, then back to original order.
export function Table({ columns, rows, empty, loading = false, error, onRetry, rowKey = (r, i) => r.id ?? r.publicId ?? i, caption, rowClassName }) {
  const { t } = useTranslation();
  const [sort, setSort] = useState(null); // { key, dir: 'asc' | 'desc' }
  const sorted = useMemo(() => {
    const col = sort && columns.find((c) => c.key === sort.key && c.sortValue);
    if (!col || !rows) return rows;
    const sign = sort.dir === 'asc' ? 1 : -1;
    return [...rows].sort((x, y) => sign * cmp(col.sortValue(x), col.sortValue(y)));
  }, [rows, sort, columns]);
  const toggle = (key) => setSort((s) => (!s || s.key !== key ? { key, dir: 'asc' } : s.dir === 'asc' ? { key, dir: 'desc' } : null));

  if (loading) {
    return (
      <div className="table-skeleton" aria-busy="true" aria-label={t('common.loading')}>
        {[0, 1, 2].map((i) => <div key={i} className="skeleton skeleton--row" />)}
      </div>
    );
  }
  if (error) {
    return <EmptyState title={error} action={onRetry ? { label: t('common.retry'), onClick: onRetry } : undefined} />;
  }
  if (!rows || rows.length === 0) {
    return typeof empty === 'string' || !empty ? <EmptyState title={empty || t('common.nothingHere')} /> : empty;
  }
  return (
    <div className="table-wrap">
      <table className="table">
        {caption && <caption className="visually-hidden">{caption}</caption>}
        <thead>
          <tr>
            {columns.map((c) => {
              const active = sort && sort.key === c.key;
              return (
                <th key={c.key} scope="col" className={c.align ? `align-${c.align}` : undefined}
                  aria-sort={c.sortValue ? (active ? (sort.dir === 'asc' ? 'ascending' : 'descending') : 'none') : undefined}>
                  {c.sortValue ? (
                    <button type="button" className={`th-sort${active ? ' th-sort--on' : ''}`} onClick={() => toggle(c.key)}>
                      {c.header}
                      <span className="th-sort__icon" aria-hidden="true">{active ? (sort.dir === 'asc' ? '▲' : '▼') : '↕'}</span>
                    </button>
                  ) : c.header}
                </th>
              );
            })}
          </tr>
        </thead>
        <tbody>
          {sorted.map((r, i) => (
            <tr key={rowKey(r, i)} className={rowClassName ? rowClassName(r) : undefined}>
              {columns.map((c) => (
                <td key={c.key} data-label={c.label ?? c.header} className={c.align ? `align-${c.align}` : undefined}>
                  {c.render ? c.render(r) : r[c.key]}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

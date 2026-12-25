import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { useTranslation } from 'react-i18next';
import { api } from '../../api/client';
import { Spinner, EmptyState, Card } from '../../components';
import { Markdown, slug } from '../../components/Markdown';

export default function LegalPage({ doc }) {
  const { t, i18n } = useTranslation();
  const q = useQuery({ queryKey: ['legal', doc, i18n.language], queryFn: () => api.get(`/public/legal/${doc}`, { lang: i18n.language }) });
  if (q.isLoading) return <Spinner label={t('common.loading')} />;
  if (q.error) return <EmptyState title={q.error.message} action={{ label: t('common.retry'), onClick: q.refetch }} />;
  const { markdown, version } = q.data.data;
  const cut = markdown.search(/^##\s/m);
  const head = cut < 0 ? markdown : markdown.slice(0, cut);
  const body = cut < 0 ? '' : markdown.slice(cut);
  const sections = [...body.matchAll(/^##\s+(.*)$/gm)].map((m) => m[1]);
  const tabs = [{ id: 'privacy', to: '/privacy', label: t('consent.privacy') }, { id: 'terms', to: '/terms', label: t('consent.terms') }];
  return (
    <article className="container legal">
      <Card>
        <nav className="legal__tabs" aria-label={t('legal.documents')}>
          {tabs.map((x) => <Link key={x.id} to={x.to} aria-current={x.id === doc ? 'page' : undefined}>{x.label}</Link>)}
        </nav>
        <Markdown source={head} />
        {sections.length > 0 && (
          <nav className="legal__toc" aria-label={t('legal.contents')}>
            <strong>{t('legal.contents')}</strong>
            <ol>{sections.map((s) => <li key={s}><a href={`#${slug(s)}`}>{s.replace(/^\d+\.\s*/, '')}</a></li>)}</ol>
          </nav>
        )}
        <Markdown source={body} anchors />
        <p className="muted">{t('legal.version', { v: version })}</p>
      </Card>
    </article>
  );
}

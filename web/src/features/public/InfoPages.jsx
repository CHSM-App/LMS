import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { useTranslation } from 'react-i18next';
import { api } from '../../api/client';
import { Card } from '../../components';

const Page = ({ children }) => (
  <div className="auth-card" style={{ maxWidth: 720 }}>
    <Card>{children}</Card>
  </div>
);

export function AboutPage() {
  const { t } = useTranslation();
  return (
    <Page>
      <h1>{t('info.about.title')}</h1>
      <p>{t('info.about.intro')}</p>
      <h2>{t('info.about.studentsTitle')}</h2>
      <ul>{[1, 2, 3].map((n) => <li key={n}>{t(`info.about.student${n}`)}</li>)}</ul>
      <h2>{t('info.about.teachersTitle')}</h2>
      <ul>{[1, 2, 3].map((n) => <li key={n}>{t(`info.about.teacher${n}`)}</li>)}</ul>
      <p className="muted">{t('info.about.languages')}</p>
      <p>{t('info.about.apply')} <Link to="/become-teacher">{t('nav.becomeTeacher')}</Link></p>
    </Page>
  );
}

export function ContactPage() {
  const { t } = useTranslation();
  const { data } = useQuery({ queryKey: ['public-config'], queryFn: () => api.get('/public/config'), staleTime: Infinity, retry: false });
  const contact = data?.data?.supportContact;
  const href = contact && (contact.includes('@') ? `mailto:${contact}` : `https://wa.me/${contact.replace(/\D/g, '')}`);
  return (
    <Page>
      <h1>{t('info.contact.title')}</h1>
      <p>{t('info.contact.intro')}</p>
      <h2>{t('info.contact.reachTitle')}</h2>
      <p>{contact ? <a href={href}>{contact}</a> : t('info.contact.none')}</p>
      <p className="muted">{t('info.contact.teacherNote')}</p>
      <p>{t('info.contact.faq')} <Link to="/faq">{t('info.linkFaq')}</Link></p>
    </Page>
  );
}

export function FaqPage() {
  const { t } = useTranslation();
  return (
    <Page>
      <h1>{t('info.faq.title')}</h1>
      {[1, 2, 3, 4, 5, 6, 7, 8, 9].map((n) => (
        <details key={n}>
          <summary>{t(`info.faq.q${n}`)}</summary>
          <p>
            {t(`info.faq.a${n}`)}{' '}
            {n === 7 && <Link to="/account/delete-info">{t('deleteInfo.title')}</Link>}
            {n === 8 && <Link to="/become-teacher">{t('nav.becomeTeacher')}</Link>}
            {n === 9 && <Link to="/contact">{t('info.linkContact')}</Link>}
          </p>
        </details>
      ))}
    </Page>
  );
}

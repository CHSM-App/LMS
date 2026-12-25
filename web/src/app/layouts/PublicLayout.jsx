import { useEffect } from 'react';
import { Link, NavLink, Outlet, useLocation } from 'react-router-dom';
import { useTranslation } from 'react-i18next';
import { useAuth, homeFor } from '../AuthProvider';
import { LanguageSwitcher } from './LanguageSwitcher';
import { CourseSearch } from './CourseSearch';
import { SubjectsMenu } from './SubjectsMenu';
import '../../design/shell.css';

// Static public routes get their own title + meta description (home/course/teacher pages set their own title).
const SEO_KEY = { '/login': 'login', '/register': 'register', '/become-teacher': 'becomeTeacher', '/terms': 'terms', '/privacy': 'privacy', '/account/delete-info': 'deleteInfo', '/about': 'about', '/contact': 'contact', '/faq': 'faq' };

export function PublicLayout() {
  const { t } = useTranslation();
  const { pathname } = useLocation();
  const seo = SEO_KEY[pathname];
  // Legal pages get a plain header (brand, language, login): no catalogue menus, like other sites' policy pages.
  const plain = ['/terms', '/privacy', '/account/delete-info', '/about', '/contact', '/faq'].includes(pathname);
  useEffect(() => {
    if (!seo) return;
    document.title = `${t(`seo.${seo}.title`)} — ${t('app.name')}`;
    document.querySelector('meta[name="description"]')?.setAttribute('content', t(`seo.${seo}.description`));
  }, [seo, t]);
  const { user } = useAuth();
  const canApplyAsTeacher = !user || user.role === 'student';
  return (
    <>
      <a className="skip-link" href="#main">{t('shell.skip')}</a>
      <header className="public-header">
        <div className="container public-header__inner">
          <Link to="/" className="public-header__brand">{t('app.name')}</Link>
          {!plain && <SubjectsMenu />}
          {!plain && <CourseSearch />}
          <nav className="public-header__nav" aria-label={t('shell.navigation')}>
            {plain && <NavLink to="/" end>{t('nav.backHome')}</NavLink>}
            {!plain && <NavLink to={user && user.role === 'student' ? '/student/browse' : '/courses'}>{t('nav.browse')}</NavLink>}
            {!plain && canApplyAsTeacher && <NavLink to="/become-teacher">{t('nav.becomeTeacher')}</NavLink>}
            <LanguageSwitcher />
            {user ? (
              <Link className="btn btn--compact btn--sm" to={homeFor(user.role)}><span className="btn__label">{t('common.dashboard')}</span></Link>
            ) : (
              <Link className="btn btn--compact btn--sm" to="/login"><span className="btn__label">{t('nav.login')}</span></Link>
            )}
          </nav>
        </div>
      </header>
      <main id="main" className="public-main" tabIndex={-1}>
        <Outlet />
      </main>
      <footer className="public-footer">
        <div className="container public-footer__links">
          <strong>{t('app.name')}</strong>
          <Link to="/about">{t('info.linkAbout')}</Link>
          <Link to="/contact">{t('info.linkContact')}</Link>
          <Link to="/faq">{t('info.linkFaq')}</Link>
          <Link to="/terms">{t('consent.terms')}</Link>
          <Link to="/privacy">{t('consent.privacy')}</Link>
          {canApplyAsTeacher && <Link to="/become-teacher">{t('nav.becomeTeacher')}</Link>}
        </div>
      </footer>
    </>
  );
}

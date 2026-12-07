import { useEffect, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import { useTranslation } from 'react-i18next';
import { Icon } from '../../components/Icon';

// Profile menu in the top bar: click the name to see Account and Log out. Closes on outside click or Escape.
export function UserMenu({ avatar, user, roleLabel, onLogout }) {
  const { t } = useTranslation();
  const [open, setOpen] = useState(false);
  const root = useRef(null);
  useEffect(() => {
    if (!open) return undefined;
    const onDown = (e) => { if (root.current && !root.current.contains(e.target)) setOpen(false); };
    const onKey = (e) => { if (e.key === 'Escape') setOpen(false); };
    document.addEventListener('mousedown', onDown);
    document.addEventListener('keydown', onKey);
    return () => { document.removeEventListener('mousedown', onDown); document.removeEventListener('keydown', onKey); };
  }, [open]);
  return (
    <div className="umenu" ref={root}>
      <button type="button" className="shell__user-chip umenu__btn" aria-haspopup="menu" aria-expanded={open} onClick={() => setOpen((o) => !o)}>
        {avatar}
        <span className="shell__user-name">{user && user.name}</span>
        <Icon name="chevronDown" size={14} />
      </button>
      {open && (
        <div className="umenu__list" role="menu">
          <div className="umenu__head"><strong>{user && user.name}</strong><span>{roleLabel}</span></div>
          <Link to="/account" role="menuitem" className="umenu__item" onClick={() => setOpen(false)}><Icon name="settings" size={18} />{t('nav.account')}</Link>
          <button type="button" role="menuitem" className="umenu__item umenu__item--danger" onClick={onLogout}><Icon name="logout" size={18} />{t('common.logout')}</button>
        </div>
      )}
    </div>
  );
}

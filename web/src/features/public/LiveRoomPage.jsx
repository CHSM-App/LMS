import { useMemo, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { Card } from '../../components';
import { LiveKitDialog } from '../live/LiveKitDialog';

// Public page the mobile app opens when a student taps Join on a LiveKit class. The app has already marked attendance
// and asks the API for the room token; it passes { url, token, title } in the address FRAGMENT (after #), which the
// browser never sends to any server, so the token does not end up in server logs.
function readRoom() {
  const p = new URLSearchParams(window.location.hash.replace(/^#/, ''));
  const url = p.get('url');
  const token = p.get('token');
  if (!url || !token || !/^wss?:\/\//.test(url)) return null;
  return { livekit: { url, token }, title: p.get('title') || '' };
}

export default function LiveRoomPage() {
  const { t } = useTranslation();
  const initial = useMemo(readRoom, []);
  const [room, setRoom] = useState(initial);
  const [failed, setFailed] = useState(false);
  const [left, setLeft] = useState(false);
  return (
    <div className="demo-page">
      <header className="demo-page__brand">{t('app.name')}</header>
      <main className="demo-page__main">
        <Card className="demo-page__card">
          <h1>{t('liveRoom.title')}</h1>
          {!initial && <p className="field__error" role="alert">{t('liveRoom.invalid')}</p>}
          {left && <p className="muted">{t('liveRoom.left')}</p>}
        </Card>
      </main>
      <LiveKitDialog livekit={room?.livekit} failed={failed} title={initial?.title || t('liveRoom.title')}
        onClose={() => { setRoom(null); setFailed(false); setLeft(true); }}
        onFailed={(err) => { setRoom(null); setFailed((err && err.message) || true); }} />
    </div>
  );
}

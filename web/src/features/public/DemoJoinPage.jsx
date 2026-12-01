import { useState } from 'react';
import { useParams } from 'react-router-dom';
import { useMutation } from '@tanstack/react-query';
import { useTranslation } from 'react-i18next';
import { api } from '../../api/client';
import { Button, Card } from '../../components';
import { LiveKitDialog } from '../live/LiveKitDialog';
import { formatDateTime } from '../../utils/format';

// Public page (no login): the link a visitor gets on WhatsApp for a live demo. The token in the address proves it is theirs;
// the room opens from 10 minutes before the start until the demo is over, and the visitor joins as a guest.
export default function DemoJoinPage() {
  const { t, i18n } = useTranslation();
  const { token } = useParams();
  const [room, setRoom] = useState(null);
  const [roomFailed, setRoomFailed] = useState(false);
  const [left, setLeft] = useState(false);
  const [problem, setProblem] = useState('');
  const m = useMutation({
    mutationFn: () => api.post('/public/demo/join', { token }),
    onSuccess: (res) => { setProblem(''); setLeft(false); setRoom(res.data); },
    onError: (e) => {
      if (e.code === 'DEMO_NOT_OPEN') setProblem(t('demoJoin.notOpen', { time: formatDateTime(e.details?.startsAt, i18n.language) }));
      else if (e.code === 'DEMO_OVER') setProblem(t('demoJoin.over'));
      else if (e.code === 'START_UNAVAILABLE') setProblem(t('demoJoin.unavailable'));
      else if (e.status === 404) setProblem(t('demoJoin.invalid'));
      else setProblem(e.message);
    },
  });
  return (
    <div className="demo-page">
      <header className="demo-page__brand">{t('app.name')}</header>
      <main className="demo-page__main">
      <Card className="demo-page__card">
        <span className="demo-page__badge">{t('demoJoin.badge')}</span>
        <h1>{t('demoJoin.title')}</h1>
        <p>{room?.course ? t('demoJoin.introCourse', { course: room.course }) : t('demoJoin.intro')}</p>
        {left && <p className="muted">{t('demoJoin.left')}</p>}
        {problem && <p className="field__error" role="alert">{problem}</p>}
        <Button size="lg" loading={m.isPending} onClick={() => m.mutate()}>{left ? t('demoJoin.rejoin') : t('demoJoin.join')}</Button>
      </Card>
      </main>
      <LiveKitDialog livekit={room?.livekit} failed={roomFailed} title={room?.course || t('demoJoin.title')}
        onClose={() => { setRoom(null); setRoomFailed(false); setLeft(true); }}
        onFailed={(err) => { setRoom(null); setRoomFailed((err && err.message) || true); }} />
    </div>
  );
}

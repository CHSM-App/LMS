import { lazy, Suspense } from 'react';
import { useTranslation } from 'react-i18next';
import { Modal, Spinner } from '../../components';

// The room code and its stylesheet are loaded only when a class is opened, so they stay out of the main bundle.
const LiveKitMeeting = lazy(() => import('./LiveKitMeeting'));

// The dialog that shows a LiveKit class. Open while `livekit` ({ url, token }) is set or `failed` is set.
// `failed` is true or the reason text (shown under the message, so a blocked join is not a mystery).
export function LiveKitDialog({ livekit, failed, title, host, onClose, onFailed }) {
  const { t } = useTranslation();
  const showRoom = !!livekit && !failed;
  return (
    <Modal open={showRoom || !!failed} title={title} onClose={onClose} size="xl" flush={showRoom}>
      {showRoom && (
        <Suspense fallback={<Spinner label={t('common.loading')} />}>
          <LiveKitMeeting livekit={livekit} host={host} onLeave={onClose} onFailed={onFailed} />
        </Suspense>
      )}
      {failed && (
        <div className="stack">
          <p>{t('liveClasses.roomFailed')}</p>
          {typeof failed === 'string' && <p className="muted">{failed}</p>}
        </div>
      )}
    </Modal>
  );
}

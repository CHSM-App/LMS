import { lazy, Suspense } from 'react';
import { useTranslation } from 'react-i18next';
import { Button, Modal, Spinner } from '../../components';

// The room code and its stylesheet are loaded only when a class is opened, so they stay out of the main bundle.
const LiveKitMeeting = lazy(() => import('./LiveKitMeeting'));

// The dialog that shows a LiveKit class. Open while `livekit` ({ url, token }) is set or `failed` is set.
// `failed` is true or the reason text (shown under the message, so a blocked join is not a mystery).
// The host (teacher) also gets an End class button: onEnd() ends the class for everyone; endError is why it failed.
export function LiveKitDialog({ livekit, failed, title, host, onClose, onFailed, onEnd, endError, ending, onConnected }) {
  const { t } = useTranslation();
  const showRoom = !!livekit && !failed;
  return (
    <Modal open={showRoom || !!failed} title={title} onClose={onClose} size="xl" flush={showRoom}
      footer={showRoom && host && onEnd ? (
        <>
          {endError && <p className="field__error" role="alert">{endError}</p>}
          <Button variant="danger" loading={ending} onClick={onEnd}>{t('liveClasses.endClass')}</Button>
        </>
      ) : undefined}>
      {showRoom && (
        <Suspense fallback={<Spinner label={t('common.loading')} />}>
          <LiveKitMeeting livekit={livekit} host={host} onLeave={onClose} onFailed={onFailed} onConnected={onConnected} />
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

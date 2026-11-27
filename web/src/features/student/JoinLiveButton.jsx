import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { api } from '../../api/client';
import { Modal } from '../../components';
import { ZoomMeeting } from './ZoomMeeting';
import { isZoomLink } from '../../utils/zoom';
import { isLiveKitLink } from '../../utils/livekit';
import { LiveKitDialog } from '../live/LiveKitDialog';

// The Join button of a live class or live lesson. Clicking it marks attendance (POST /student/live-classes/:id/join).
// Meet: the link opens in a new tab as before. Zoom: the class opens inside this page; if that is not possible
// (SDK not set up, SDK error, no zoom block) the dialog says so and offers an "Open in Zoom" link, so a student is never blocked.
export function JoinLiveButton({ liveClassId, meetLink, className, label, title }) {
  const { t } = useTranslation();
  const [zoom, setZoom] = useState(null);
  // Set when the class cannot open here. The dialog then offers a real link: a tab opened later from code would be blocked by the browser.
  const [fallback, setFallback] = useState(false);
  const [livekit, setLivekit] = useState(null);
  const [roomFailed, setRoomFailed] = useState(false);

  // LiveKit: the class always opens inside this page. There is no outside link, so a problem is only a message.
  if (isLiveKitLink(meetLink) && liveClassId) {
    const joinRoom = async () => {
      try {
        const res = await api.post(`/student/live-classes/${liveClassId}/join`, {});
        if (res && res.data && res.data.livekit) setLivekit(res.data.livekit);
        else setRoomFailed(true);
      } catch (err) {
        setRoomFailed((err && err.message) || true);
      }
    };
    return (
      <>
        <button type="button" className={className} onClick={joinRoom}><span className="btn__label">{label}</span></button>
        <LiveKitDialog livekit={livekit} failed={roomFailed} title={title} onClose={() => { setLivekit(null); setRoomFailed(false); }}
          onFailed={(err) => { setLivekit(null); setRoomFailed((err && err.message) || true); }} />
      </>
    );
  }

  async function onClick(e) {
    if (!isZoomLink(meetLink) || !liveClassId) {
      if (liveClassId) api.post(`/student/live-classes/${liveClassId}/join`, {}).catch(() => {});
      return;
    }
    e.preventDefault();
    try {
      const res = await api.post(`/student/live-classes/${liveClassId}/join`, {});
      if (res && res.data && res.data.zoom) setZoom(res.data.zoom);
      else setFallback(true);
    } catch (_) {
      setFallback(true);
    }
  }

  function failed() {
    setZoom(null);
    setFallback(true);
  }

  function close() {
    setZoom(null);
    setFallback(false);
  }

  return (
    <>
      <a className={className} href={meetLink} target="_blank" rel="noopener noreferrer" onClick={onClick}>
        <span className="btn__label">{label}</span>
      </a>
      <Modal open={!!zoom || fallback} title={title} onClose={close} size="xl" flush={!!zoom}>
        {zoom && <ZoomMeeting zoom={zoom} onFailed={failed} />}
        {!zoom && fallback && (
          <div className="stack">
            <p>{t('liveClasses.zoomFailed')}</p>
            <p><a className="btn btn--primary" href={meetLink} target="_blank" rel="noopener noreferrer"><span className="btn__label">{t('liveClasses.openInZoom')}</span></a></p>
          </div>
        )}
      </Modal>
    </>
  );
}

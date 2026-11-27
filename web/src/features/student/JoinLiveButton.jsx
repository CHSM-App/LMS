import { useState } from 'react';
import { api } from '../../api/client';
import { Modal } from '../../components';
import { ZoomMeeting } from './ZoomMeeting';

const isZoomLink = (url) => {
  try {
    const u = new URL(url);
    return u.protocol === 'https:' && (u.hostname === 'zoom.us' || u.hostname.endsWith('.zoom.us'));
  } catch (_) {
    return false;
  }
};

// The Join button of a live class or live lesson. Clicking it marks attendance (POST /student/live-classes/:id/join).
// Meet: the link opens in a new tab as before. Zoom: the class opens inside this page; if that is not possible
// (SDK not set up, SDK error, no zoom block) the link opens in a new tab, so a student is never blocked.
export function JoinLiveButton({ liveClassId, meetLink, className, label, title }) {
  const [zoom, setZoom] = useState(null);
  const [useLink, setUseLink] = useState(false);
  const openTab = () => window.open(meetLink, '_blank', 'noopener');

  async function onClick(e) {
    if (!isZoomLink(meetLink) || useLink || !liveClassId) {
      if (liveClassId) api.post(`/student/live-classes/${liveClassId}/join`, {}).catch(() => {});
      return;
    }
    e.preventDefault();
    try {
      const res = await api.post(`/student/live-classes/${liveClassId}/join`, {});
      if (res && res.data && res.data.zoom) setZoom(res.data.zoom);
      else openTab();
    } catch (_) {
      openTab();
    }
  }

  function failed() {
    setZoom(null);
    setUseLink(true);
    openTab();
  }

  return (
    <>
      <a className={className} href={meetLink} target="_blank" rel="noopener noreferrer" onClick={onClick}>
        <span className="btn__label">{label}</span>
      </a>
      <Modal open={!!zoom} title={title} onClose={() => setZoom(null)} size="xl" flush>
        {zoom && <ZoomMeeting zoom={zoom} onFailed={failed} />}
      </Modal>
    </>
  );
}

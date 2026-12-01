import { useEffect, useRef } from 'react';
import '@livekit/components-styles';
import { LiveKitRoom, VideoConference, useRoomContext } from '@livekit/components-react';

// In development React starts every effect twice, so the room connects, disconnects and connects again.
// The first disconnect must not close the class, and its "Client initiated disconnect" error is not a failure.
const SELF_DISCONNECT = /client initiated disconnect/i;
const GRACE_MS = 400;

// Tells the page when the person has really left: disconnected and still not back after a short wait.
function LeaveWatcher({ onLeave }) {
  const room = useRoomContext();
  // A ref, so a re-render (new onLeave function) does not cancel a pending leave.
  const leave = useRef(onLeave);
  leave.current = onLeave;
  useEffect(() => {
    let timer;
    const gone = () => { clearTimeout(timer); timer = setTimeout(() => { if (room.state === 'disconnected') leave.current(); }, GRACE_MS); };
    const back = () => clearTimeout(timer);
    room.on('disconnected', gone);
    room.on('connected', back);
    return () => { clearTimeout(timer); room.off('disconnected', gone); room.off('connected', back); };
  }, [room]);
  return null;
}

// A LiveKit class inside the page. `livekit` is the block the API returns: { url, token }.
// The teacher (host) joins with mic and camera on; a student joins muted and turns them on when needed.
// Leaving (the Leave button) calls onLeave; a connection problem calls onFailed.
export default function LiveKitMeeting({ livekit, host, onLeave, onFailed, onConnected }) {
  const failed = (err) => {
    if (err && SELF_DISCONNECT.test(err.message || '')) return;
    console.error('LiveKit room error', err);
    onFailed(err);
  };
  // Browsers hide the camera and microphone on pages that are not HTTPS (or localhost).
  // Then the room still opens, watch only, instead of failing on getUserMedia.
  const canCapture = typeof navigator !== 'undefined' && !!navigator.mediaDevices?.getUserMedia;
  return (
    <div className="livekit-root" data-lk-theme="default">
      <LiveKitRoom serverUrl={livekit.url} token={livekit.token} connect audio={!!host && canCapture} video={!!host && canCapture} onError={failed} onConnected={onConnected}>
        <LeaveWatcher onLeave={onLeave} />
        <VideoConference />
      </LiveKitRoom>
    </div>
  );
}

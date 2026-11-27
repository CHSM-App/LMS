import '@livekit/components-styles';
import { LiveKitRoom, VideoConference } from '@livekit/components-react';

// A LiveKit class inside the page. `livekit` is the block the API returns: { url, token }.
// The teacher (host) joins with mic and camera on; a student joins muted and turns them on when needed.
// Leaving (the Leave button) calls onLeave; a connection problem calls onFailed.
export default function LiveKitMeeting({ livekit, host, onLeave, onFailed }) {
  return (
    <div className="livekit-root" data-lk-theme="default">
      <LiveKitRoom serverUrl={livekit.url} token={livekit.token} connect audio={!!host} video={!!host} onDisconnected={onLeave} onError={(err) => { console.error('LiveKit room error', err); onFailed(err); }}>
        <VideoConference />
      </LiveKitRoom>
    </div>
  );
}

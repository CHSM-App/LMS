import { useEffect, useRef } from 'react';

// Runs a Zoom meeting inside the page with the Meeting SDK (Component View).
// `zoom` is the block the join endpoint returns: { sdkKey, meetingNumber, passcode, signature, userName }.
// If the SDK cannot start, onFailed() lets the caller open the link in a new tab instead.
export function ZoomMeeting({ zoom, onFailed }) {
  const rootRef = useRef(null);
  const failedRef = useRef(onFailed);
  failedRef.current = onFailed;

  useEffect(() => {
    let cancelled = false;
    let client = null;
    let sdk = null;
    let joined = false;
    (async () => {
      try {
        // Loaded only when a class is joined, so the SDK stays out of the main bundle.
        const { default: ZoomMtgEmbedded } = await import('@zoom/meetingsdk/embedded');
        if (cancelled) return;
        sdk = ZoomMtgEmbedded;
        client = ZoomMtgEmbedded.createClient();
        await client.init({ zoomAppRoot: rootRef.current, language: 'en-US' });
        if (cancelled) return;
        await client.join({
          signature: zoom.signature,
          sdkKey: zoom.sdkKey,
          meetingNumber: zoom.meetingNumber,
          password: zoom.passcode,
          userName: zoom.userName,
        });
        joined = true;
        if (cancelled) await client.leaveMeeting();
      } catch (err) {
        if (!cancelled) failedRef.current?.(err);
      }
    })();
    return () => {
      cancelled = true;
      // Leave, then destroy the client: the SDK hands out one shared client, so a later Join in this page must start clean.
      if (sdk) Promise.resolve(joined ? client.leaveMeeting() : null).catch(() => {}).finally(() => { try { sdk.destroyClient(); } catch (_) { /* nothing to destroy */ } });
    };
  }, [zoom]);

  return <div ref={rootRef} className="zoom-root" />;
}

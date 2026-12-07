import { useState } from 'react';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useTranslation } from 'react-i18next';
import { api } from '../../../api/client';
import { Button, Input, Modal } from '../../../components';
import { Icon } from '../../../components/Icon';
import { isZoomLink } from '../../../utils/zoom';
import { isLiveKitLink, canStartClass } from '../../../utils/livekit';
import { LiveKitDialog } from '../../live/LiveKitDialog';

// Teacher side of a class's Meet link: "Join" opens Meet when the link exists;
// "Add Meet link" asks for one when it doesn't. The teacher can open Meet any time (host).
export function MeetLinkAction({ liveClass: r, onSaved, size = 'sm' }) {
  const { t } = useTranslation();
  const [open, setOpen] = useState(false);
  // A finished LiveKit class can no longer be started; its recording (if any) can be downloaded.
  if (r.meetLink && isLiveKitLink(r.meetLink) && r.status === 'completed') return <RecordingButton id={r.id} size={size} />;
  // Cancelled or finished classes cannot be started again.
  if (r.meetLink && (isZoomLink(r.meetLink) || isLiveKitLink(r.meetLink)) && !canStartClass(r)) return r.status === 'cancelled' ? null : <span className="muted">{t('liveClasses.classOver')}</span>;
  if (r.meetLink && (isZoomLink(r.meetLink) || isLiveKitLink(r.meetLink))) return <StartClassButton id={r.id} size={size} meetLink={r.meetLink} title={r.topic} />;
  if (r.meetLink) {
    return (
      <a className={`btn btn--compact btn--${size}`} href={r.meetLink} target="_blank" rel="noopener noreferrer">
        <span className="btn__label">{t('liveClasses.join')}</span>
      </a>
    );
  }
  if (!r.needsMeetLink) return <span className="muted">{t('liveClasses.noLink')}</span>;
  return (
    <>
      <GenerateButton id={r.id} size={size} onSaved={onSaved} />{' '}
      <Button variant="secondary" size={size} onClick={() => setOpen(true)}>{t('liveClasses.addLink')}</Button>
      {open && <AddLinkDialog id={r.id} onClose={() => setOpen(false)} onSaved={() => { setOpen(false); onSaved?.(); }} />}
    </>
  );
}

// Download of a class recording. The API checks that the class is mine and signs a fresh link on every click (valid for an hour).
export function RecordingButton({ id, size = 'sm' }) {
  const { t } = useTranslation();
  const [note, setNote] = useState('');
  const m = useMutation({
    mutationFn: () => api.get(`/teacher/live-classes/${id}/recording`),
    onSuccess: (res) => {
      const rec = res.data;
      if (rec.status === 'ready' && rec.url) { setNote(''); window.open(rec.url, '_blank', 'noopener'); return; }
      setNote(t({ none: 'liveClasses.recordingNone', failed: 'liveClasses.recordingFailed' }[rec.status] || 'liveClasses.recordingPreparing'));
    },
    onError: (e) => setNote(e.message),
  });
  return (
    <>
      <Button size={size} variant="secondary" loading={m.isPending} onClick={() => m.mutate()} aria-label={t('liveClasses.recordingDownload')} title={t('liveClasses.recordingDownload')}><Icon name="download" size={18} /></Button>
      {note && <p className="muted" role="status">{note}</p>}
    </>
  );
}

// Zoom: the teacher starts the class as host. The start link expires, so the API fetches a fresh one on every click.
// LiveKit: the teacher joins as host inside this page (a dialog), so there is no outside link.
export function StartClassButton({ id, size = 'sm', meetLink, title }) {
  const { t } = useTranslation();
  const [error, setError] = useState('');
  const [room, setRoom] = useState(null);
  const [roomFailed, setRoomFailed] = useState(false);
  const [endError, setEndError] = useState('');
  const qc = useQueryClient();
  const livekitClass = isLiveKitLink(meetLink);
  const m = useMutation({
    mutationFn: () => api.post(`/teacher/live-classes/${id}/start`),
    onSuccess: (res) => {
      setError('');
      if (res.data.livekit) setRoom(res.data.livekit);
      else window.open(res.data.startUrl, '_blank', 'noopener');
    },
    onError: (e) => setError(e.message),
  });
  // Ends the class for everyone: the room is closed and the class is completed. Asks first, it cannot be undone.
  const endM = useMutation({
    mutationFn: () => api.post(`/teacher/live-classes/${id}/end`),
    onSuccess: () => { setEndError(''); setRoom(null); qc.invalidateQueries(); },
    onError: (e) => setEndError(e.message),
  });
  // The teacher is in the room: start recording it. A recording problem is silent, it must never disturb the class.
  const startRecording = () => { api.post(`/teacher/live-classes/${id}/recording/start`).catch(() => {}); };
  const endClass = () => { if (window.confirm(t('liveClasses.endConfirm'))) endM.mutate(); };
  return (
    <>
      <Button size={size} loading={m.isPending} onClick={() => m.mutate()}>{t('liveClasses.startClass')}</Button>
      {error && <p className="field__error" role="alert">{error}</p>}
      {livekitClass && (
        <LiveKitDialog livekit={room} failed={roomFailed} host title={title || t('liveClasses.startClass')} onEnd={endClass} endError={endError} ending={endM.isPending} onConnected={startRecording}
          onClose={() => { setRoom(null); setRoomFailed(false); setEndError(''); }} onFailed={(err) => { setRoom(null); setRoomFailed((err && err.message) || true); }} />
      )}
      {/* Start failed (Zoom down, or a meeting from another Zoom account): the plain link still lets the teacher in. */}
      {error && meetLink && !livekitClass && (
        <a className={`btn btn--compact btn--${size}`} href={meetLink} target="_blank" rel="noopener noreferrer"><span className="btn__label">{t('liveClasses.join')}</span></a>
      )}
    </>
  );
}

// Makes the link through the Calendar API. A failure says why (for example: paste a link instead).
function GenerateButton({ id, size, onSaved }) {
  const { t } = useTranslation();
  const [error, setError] = useState('');
  const m = useMutation({
    mutationFn: () => api.post(`/teacher/live-classes/${id}/meet-link/generate`),
    onSuccess: () => { setError(''); onSaved?.(); },
    onError: (e) => setError(e.message),
  });
  return (
    <>
      <Button size={size} loading={m.isPending} onClick={() => m.mutate()}>{t('liveClasses.generateLink')}</Button>
      {error && <p className="field__error" role="alert">{error}</p>}
    </>
  );
}

function AddLinkDialog({ id, onClose, onSaved }) {
  const { t } = useTranslation();
  const [link, setLink] = useState('');
  const [error, setError] = useState('');
  const m = useMutation({
    mutationFn: () => api.put(`/teacher/live-classes/${id}/meet-link`, { meetLink: link.trim() }),
    onSuccess: onSaved,
    onError: (e) => setError(e.message),
  });
  return (
    <Modal open title={t('liveClasses.addLinkTitle')} onClose={onClose}
      footer={<><Button variant="secondary" onClick={onClose}>{t('common.cancel')}</Button><Button loading={m.isPending} onClick={() => (link.trim() ? m.mutate() : setError(t('validation.required')))}>{t('liveClasses.saveLink')}</Button></>}>
      <Input label={t('liveClasses.linkLabel')} value={link} onChange={(e) => setLink(e.target.value)} placeholder="https://meet.google.com/abc-defg-hij"
        hint={t('liveClasses.addLinkHint')} error={error} required />
    </Modal>
  );
}

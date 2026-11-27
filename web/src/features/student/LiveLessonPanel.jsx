import { useTranslation } from 'react-i18next';
import { fileUrl } from '../../api/client';
import { LiveStageBadge, VideoFrame } from '../../components';
import { formatDateTime } from '../../utils/format';
import { JoinLiveButton } from './JoinLiveButton';

// A live lesson in the player: Upcoming → Live now (Join) → Ended ("Recording coming soon") → Recorded (plays).
export function LiveLessonPanel({ content: c, onTimeUpdate, onEnded }) {
  const { t, i18n } = useTranslation();
  const { stage, startsAt, meetLink } = c.live;
  // My batch has no date for this lesson yet.
  if (stage === 'unscheduled') {
    return (
      <div className="stack">
        <p className="row"><LiveStageBadge stage={stage} /></p>
        <p>{t('content.live.scheduleSoon')}</p>
      </div>
    );
  }
  return (
    <div className="stack">
      <p className="row">
        <LiveStageBadge stage={stage} />
        <span className="muted">{t('content.live.startsOn', { when: formatDateTime(startsAt, i18n.language) })}</span>
      </p>
      {stage === 'upcoming' && <p className="field__hint">{t('content.live.joinOpens')}</p>}
      {stage === 'live' && meetLink && (
        <p>
          <JoinLiveButton liveClassId={c.live.liveClassId} meetLink={meetLink} className="btn btn--primary" label={t('content.live.join')} title={c.title} />
        </p>
      )}
      {stage === 'live' && !meetLink && <p className="field__hint">{t('content.live.waitingForLink')}</p>}
      {stage === 'ended' && <p>{t('content.live.recordingSoon')}</p>}
      {stage === 'cancelled' && <p>{t('content.live.cancelledText')}</p>}
      {stage === 'recorded' && (
        <VideoFrame source={c.videoSource} url={c.videoSource === 'upload' ? fileUrl(c.url) : c.url} title={c.title} startAt={c.lastPositionSec || 0}
          onTimeUpdate={c.videoSource === 'upload' ? onTimeUpdate : undefined} onEnded={onEnded} />
      )}
    </div>
  );
}

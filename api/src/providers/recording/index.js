const livekit = require('../livekit');

// Class recordings: LiveKit Egress records a room into the S3-compatible bucket (Cloudflare R2, S3, ...).
// Env: RECORDING_S3_ENDPOINT, RECORDING_S3_BUCKET, RECORDING_S3_ACCESS_KEY, RECORDING_S3_SECRET (plus the LIVEKIT_* values).
// The bucket is private; a teacher gets a signed link that lasts an hour. Secrets never leave the server.
const DOWNLOAD_TTL_SEC = 3600;

const isConfigured = () => livekit.isConfigured() && Boolean(
  process.env.RECORDING_S3_ENDPOINT && process.env.RECORDING_S3_BUCKET && process.env.RECORDING_S3_ACCESS_KEY && process.env.RECORDING_S3_SECRET,
);

const pad = (n) => String(n).padStart(2, '0');
// recordings/teacher-<id>/class-<id>-<yyyymmdd-hhmmss>.mp4 (UTC): organised by teacher, unique per recording.
function keyFor({ teacherId, classId, now = new Date() }) {
  const d = new Date(now);
  const stamp = `${d.getUTCFullYear()}${pad(d.getUTCMonth() + 1)}${pad(d.getUTCDate())}-${pad(d.getUTCHours())}${pad(d.getUTCMinutes())}${pad(d.getUTCSeconds())}`;
  return `recordings/teacher-${teacherId}/class-${classId}-${stamp}.mp4`;
}

const egressClient = () => {
  const { EgressClient } = require('livekit-server-sdk');
  return new EgressClient(process.env.LIVEKIT_URL.replace(/^wss:/, 'https:').replace(/^ws:/, 'http:'), process.env.LIVEKIT_API_KEY, process.env.LIVEKIT_API_SECRET);
};

// Starts recording the room as an MP4 into the bucket under `key`. Returns the egress id.
async function start({ link, key }) {
  const room = livekit.roomOf(link);
  if (!isConfigured()) throw new Error('Recording is not configured');
  const { EncodedFileOutput, EncodedFileType, S3Upload } = require('livekit-server-sdk');
  const output = new EncodedFileOutput({
    fileType: EncodedFileType.MP4,
    filepath: key,
    output: {
      case: 's3',
      value: new S3Upload({
        accessKey: process.env.RECORDING_S3_ACCESS_KEY,
        secret: process.env.RECORDING_S3_SECRET,
        bucket: process.env.RECORDING_S3_BUCKET,
        endpoint: process.env.RECORDING_S3_ENDPOINT,
        region: 'auto',
        forcePathStyle: true,
      }),
    },
  });
  const info = await egressClient().startRoomCompositeEgress(room, output, { layout: 'speaker' });
  return info.egressId;
}

// Stops the recording (the file is finished and uploaded). One that already ended counts as stopped.
async function stop(egressId) {
  if (!isConfigured()) throw new Error('Recording is not configured');
  try {
    await egressClient().stopEgress(egressId);
  } catch (err) {
    if (err && (err.status === 404 || err.status === 412 || /already|not found|not active/i.test(err.message || ''))) return true;
    throw err;
  }
  return true;
}

const STATUS = {
  EGRESS_STARTING: 'recording',
  EGRESS_ACTIVE: 'recording',
  EGRESS_ENDING: 'processing',
  EGRESS_COMPLETE: 'ready',
  EGRESS_FAILED: 'failed',
  EGRESS_ABORTED: 'failed',
  EGRESS_LIMIT_REACHED: 'failed',
};

// 'recording' | 'processing' | 'ready' | 'failed' for one egress; unknown to LiveKit counts as failed.
async function status(egressId) {
  if (!isConfigured()) throw new Error('Recording is not configured');
  const { EgressStatus } = require('livekit-server-sdk');
  const list = await egressClient().listEgress({ egressId });
  const info = list && list[0];
  if (!info) return 'failed';
  return STATUS[EgressStatus[info.status]] || 'failed';
}

// A signed link to download the file, valid for an hour.
async function downloadUrl(key) {
  if (!isConfigured()) throw new Error('Recording is not configured');
  const { S3Client, GetObjectCommand } = require('@aws-sdk/client-s3');
  const { getSignedUrl } = require('@aws-sdk/s3-request-presigner');
  const s3 = new S3Client({
    region: 'auto',
    endpoint: process.env.RECORDING_S3_ENDPOINT,
    forcePathStyle: true,
    credentials: { accessKeyId: process.env.RECORDING_S3_ACCESS_KEY, secretAccessKey: process.env.RECORDING_S3_SECRET },
  });
  const name = String(key).split('/').pop();
  return getSignedUrl(s3, new GetObjectCommand({ Bucket: process.env.RECORDING_S3_BUCKET, Key: key, ResponseContentDisposition: `attachment; filename="${name}"` }), { expiresIn: DOWNLOAD_TTL_SEC });
}

module.exports = { isConfigured, keyFor, start, stop, status, downloadUrl };

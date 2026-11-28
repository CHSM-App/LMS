const ENV = { ...process.env };
beforeEach(() => {
  process.env.LIVEKIT_URL = 'wss://lms-test.livekit.cloud';
  process.env.LIVEKIT_API_KEY = 'APIkey1';
  process.env.LIVEKIT_API_SECRET = 'secret-one-secret-one-secret-one-1234';
  process.env.RECORDING_S3_ENDPOINT = 'https://acct.r2.cloudflarestorage.com';
  process.env.RECORDING_S3_BUCKET = 'lms-recordings';
  process.env.RECORDING_S3_ACCESS_KEY = 'AKIATESTKEY';
  process.env.RECORDING_S3_SECRET = 's3-secret-s3-secret-s3-secret-1234567';
  jest.resetModules();
});
afterEach(() => {
  process.env = { ...ENV };
  jest.restoreAllMocks();
});

const LINK = 'livekit:lms-0123456789abcdef';

describe('Recording provider', () => {
  test('isConfigured needs LiveKit and all four RECORDING_S3_* values', () => {
    const rec = require('../../src/providers/recording');
    expect(rec.isConfigured()).toBe(true);
    delete process.env.RECORDING_S3_SECRET;
    expect(rec.isConfigured()).toBe(false);
  });

  test('isConfigured is false without LiveKit', () => {
    delete process.env.LIVEKIT_API_KEY;
    expect(require('../../src/providers/recording').isConfigured()).toBe(false);
  });

  test('keyFor puts the file under the teacher and the class, with a time stamp', () => {
    const rec = require('../../src/providers/recording');
    expect(rec.keyFor({ teacherId: 7, classId: 21, now: new Date('2026-06-15T12:34:56Z') })).toBe('recordings/teacher-7/class-21-20260615-123456.mp4');
  });

  test('start records the room as an MP4 into the bucket under that key and returns the egress id', async () => {
    const sdk = require('livekit-server-sdk');
    const spy = jest.spyOn(sdk.EgressClient.prototype, 'startRoomCompositeEgress').mockResolvedValue({ egressId: 'EG_abc' });
    const rec = require('../../src/providers/recording');
    const id = await rec.start({ link: LINK, key: 'recordings/teacher-7/class-21-x.mp4' });
    expect(id).toBe('EG_abc');
    const [room, output] = spy.mock.calls[0];
    expect(room).toBe('lms-0123456789abcdef');
    expect(output.filepath).toBe('recordings/teacher-7/class-21-x.mp4');
    expect(output.fileType).toBe(sdk.EncodedFileType.MP4);
    expect(output.output.case).toBe('s3');
    expect(output.output.value).toMatchObject({ bucket: 'lms-recordings', endpoint: 'https://acct.r2.cloudflarestorage.com', accessKey: 'AKIATESTKEY' });
  });

  test('start refuses when not configured or for a non-LiveKit link', async () => {
    const rec = require('../../src/providers/recording');
    await expect(rec.start({ link: 'https://zoom.us/j/81234567890', key: 'k' })).rejects.toThrow('Not a LiveKit room');
    delete process.env.RECORDING_S3_BUCKET;
    await expect(rec.start({ link: LINK, key: 'k' })).rejects.toThrow('Recording is not configured');
  });

  test('stop ends the egress and treats one that already ended as done', async () => {
    const sdk = require('livekit-server-sdk');
    const spy = jest.spyOn(sdk.EgressClient.prototype, 'stopEgress').mockResolvedValue({});
    const rec = require('../../src/providers/recording');
    await expect(rec.stop('EG_abc')).resolves.toBe(true);
    expect(spy).toHaveBeenCalledWith('EG_abc');
    spy.mockRejectedValue(Object.assign(new Error('egress already ended'), { status: 412 }));
    await expect(rec.stop('EG_abc')).resolves.toBe(true);
  });

  test('stop reports a LiveKit outage', async () => {
    const sdk = require('livekit-server-sdk');
    jest.spyOn(sdk.EgressClient.prototype, 'stopEgress').mockRejectedValue(Object.assign(new Error('unavailable'), { status: 503 }));
    await expect(require('../../src/providers/recording').stop('EG_abc')).rejects.toThrow('unavailable');
  });

  test.each([
    ['EGRESS_STARTING', 'recording'],
    ['EGRESS_ACTIVE', 'recording'],
    ['EGRESS_ENDING', 'processing'],
    ['EGRESS_COMPLETE', 'ready'],
    ['EGRESS_FAILED', 'failed'],
    ['EGRESS_ABORTED', 'failed'],
    ['EGRESS_LIMIT_REACHED', 'failed'],
  ])('status maps %s to %s', async (name, expected) => {
    const sdk = require('livekit-server-sdk');
    jest.spyOn(sdk.EgressClient.prototype, 'listEgress').mockResolvedValue([{ egressId: 'EG_abc', status: sdk.EgressStatus[name] }]);
    await expect(require('../../src/providers/recording').status('EG_abc')).resolves.toBe(expected);
  });

  test('status is failed when LiveKit does not know the egress', async () => {
    const sdk = require('livekit-server-sdk');
    jest.spyOn(sdk.EgressClient.prototype, 'listEgress').mockResolvedValue([]);
    await expect(require('../../src/providers/recording').status('EG_gone')).resolves.toBe('failed');
  });

  test('downloadUrl is a signed link for that file that expires in an hour and never carries the secret', async () => {
    const rec = require('../../src/providers/recording');
    const url = await rec.downloadUrl('recordings/teacher-7/class-21-x.mp4');
    expect(url).toContain('recordings/teacher-7/class-21-x.mp4');
    expect(url).toContain('X-Amz-Expires=3600');
    expect(url).toContain('X-Amz-Signature=');
    expect(decodeURIComponent(url)).toContain('attachment');
    expect(url).not.toContain(process.env.RECORDING_S3_SECRET);
  });
});

import { render, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import * as client from '../../../api/client';
import { JoinLiveButton } from '../JoinLiveButton';

const sdk = vi.hoisted(() => ({
  init: vi.fn(),
  join: vi.fn(),
  leaveMeeting: vi.fn(),
  destroy: vi.fn(),
}));
vi.mock('@zoom/meetingsdk/embedded', () => ({ default: { createClient: () => sdk, destroyClient: () => sdk.destroy() } }));

const ZOOM = 'https://us05web.zoom.us/j/81234567890?pwd=abc';
const MEET = 'https://meet.google.com/abc-defg-hij';
const zoomBlock = { sdkKey: 'k1', meetingNumber: '81234567890', passcode: 'abc', signature: 'a.b.c', role: 0, userName: 'Meera' };

beforeEach(() => {
  sdk.init.mockReset().mockResolvedValue(undefined);
  sdk.join.mockReset().mockResolvedValue(undefined);
  sdk.leaveMeeting.mockReset().mockResolvedValue(undefined);
  sdk.destroy.mockReset();
});
afterEach(() => vi.restoreAllMocks());

const button = (props) => render(<JoinLiveButton liveClassId={2} className="btn" label="Join" title="Algebra" {...props} />);

test('Join on a Zoom class posts /join and shows the meeting inside a dialog', async () => {
  const post = vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: ZOOM, zoom: zoomBlock } });
  const open = vi.spyOn(window, 'open').mockReturnValue(null);
  button({ meetLink: ZOOM });
  await userEvent.click(screen.getByRole('link', { name: 'Join' }));
  expect(post).toHaveBeenCalledWith('/student/live-classes/2/join', {});
  expect(await screen.findByRole('dialog')).toBeInTheDocument();
  await waitFor(() => expect(sdk.join).toHaveBeenCalledWith({ signature: 'a.b.c', sdkKey: 'k1', meetingNumber: '81234567890', password: 'abc', userName: 'Meera' }));
  expect(sdk.init).toHaveBeenCalledWith(expect.objectContaining({ zoomAppRoot: expect.any(HTMLElement) }));
  expect(open).not.toHaveBeenCalled();
});

test('Join on a Meet class keeps opening the link and marks attendance', async () => {
  const post = vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: MEET } });
  button({ meetLink: MEET });
  const link = screen.getByRole('link', { name: 'Join' });
  expect(link).toHaveAttribute('href', MEET);
  link.addEventListener('click', (e) => e.preventDefault());
  await userEvent.click(link);
  expect(post).toHaveBeenCalledWith('/student/live-classes/2/join', {});
  expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
});

const expectFallbackDialog = async (open) => {
  const dialog = await screen.findByRole('dialog');
  expect(dialog).toHaveTextContent('Could not open the class here');
  // A real link the student clicks: a tab opened later from code would be blocked by the browser.
  expect(within(dialog).getByRole('link', { name: 'Open in Zoom' })).toHaveAttribute('href', ZOOM);
  expect(open).not.toHaveBeenCalled();
};

test('when the Zoom SDK cannot start, the dialog stays with a message and an Open in Zoom link', async () => {
  vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: ZOOM, zoom: zoomBlock } });
  sdk.join.mockRejectedValue(new Error('sdk down'));
  const open = vi.spyOn(window, 'open').mockReturnValue(null);
  button({ meetLink: ZOOM });
  await userEvent.click(screen.getByRole('link', { name: 'Join' }));
  await expectFallbackDialog(open);
});

test('a Zoom class whose join answer has no zoom block shows the same fallback', async () => {
  vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: ZOOM } });
  const open = vi.spyOn(window, 'open').mockReturnValue(null);
  button({ meetLink: ZOOM });
  await userEvent.click(screen.getByRole('link', { name: 'Join' }));
  await expectFallbackDialog(open);
  expect(sdk.join).not.toHaveBeenCalled();
});

test('a failed /join call shows the fallback too (a student is never blocked)', async () => {
  vi.spyOn(client.api, 'post').mockRejectedValue(new Error('offline'));
  const open = vi.spyOn(window, 'open').mockReturnValue(null);
  button({ meetLink: ZOOM });
  await userEvent.click(screen.getByRole('link', { name: 'Join' }));
  await expectFallbackDialog(open);
});

test('closing the dialog leaves the meeting', async () => {
  vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: ZOOM, zoom: zoomBlock } });
  button({ meetLink: ZOOM });
  await userEvent.click(screen.getByRole('link', { name: 'Join' }));
  await screen.findByRole('dialog');
  await waitFor(() => expect(sdk.join).toHaveBeenCalled());
  await userEvent.click(screen.getByRole('button', { name: 'Close' }));
  await waitFor(() => expect(sdk.leaveMeeting).toHaveBeenCalled());
  expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
  // The SDK client is destroyed, so joining again in the same page starts clean.
  expect(sdk.destroy).toHaveBeenCalled();
});

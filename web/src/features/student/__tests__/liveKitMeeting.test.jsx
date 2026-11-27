import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import * as client from '../../../api/client';
import { JoinLiveButton } from '../JoinLiveButton';
import { StartClassButton } from '../../teacher/ops/MeetLinkAction';
import { isLiveKitLink } from '../../../utils/livekit';

const room = vi.hoisted(() => ({ props: null }));
vi.mock('@livekit/components-react', () => ({
  LiveKitRoom: (props) => {
    room.props = props;
    return (
      <div data-testid="lk-room" data-server-url={props.serverUrl} data-token={props.token}>
        <button type="button" onClick={() => props.onError && props.onError(new Error('rtc down'))}>break</button>
        {props.children}
      </div>
    );
  },
  VideoConference: () => <div data-testid="lk-conference" />,
}));
vi.mock('@livekit/components-styles', () => ({}));

const LK = 'livekit:lms-0123456789abcdef';
const block = { url: 'wss://lms-test.livekit.cloud', token: 'a.b.c' };

beforeEach(() => { room.props = null; });
afterEach(() => vi.restoreAllMocks());

const joinButton = (props) => render(<JoinLiveButton liveClassId={2} className="btn" label="Join" title="Algebra" {...props} />);

test('isLiveKitLink recognises only room links', () => {
  expect(isLiveKitLink(LK)).toBe(true);
  expect(isLiveKitLink('livekit:lms-xyz')).toBe(false);
  expect(isLiveKitLink('https://meet.google.com/abc-defg-hij')).toBe(false);
  expect(isLiveKitLink(null)).toBe(false);
});

test('Join on a LiveKit class posts /join and shows the room inside a dialog, no new tab', async () => {
  const post = vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: LK, livekit: block } });
  const open = vi.spyOn(window, 'open').mockReturnValue(null);
  joinButton({ meetLink: LK });
  await userEvent.click(screen.getByRole('button', { name: 'Join' }));
  expect(post).toHaveBeenCalledWith('/student/live-classes/2/join', {});
  expect(await screen.findByRole('dialog')).toBeInTheDocument();
  const el = await screen.findByTestId('lk-room');
  expect(el).toHaveAttribute('data-server-url', 'wss://lms-test.livekit.cloud');
  expect(el).toHaveAttribute('data-token', 'a.b.c');
  expect(await screen.findByTestId('lk-conference')).toBeInTheDocument();
  expect(room.props.connect).toBe(true);
  expect(open).not.toHaveBeenCalled();
});

test('a LiveKit class whose join answer has no livekit block shows a message, not a broken link', async () => {
  vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: LK } });
  joinButton({ meetLink: LK });
  await userEvent.click(screen.getByRole('button', { name: 'Join' }));
  const dialog = await screen.findByRole('dialog');
  expect(dialog).toHaveTextContent('Could not open the class here');
  expect(screen.queryByTestId('lk-room')).not.toBeInTheDocument();
  expect(screen.queryByRole('link')).not.toBeInTheDocument();
});

test('a failed /join call shows the same message', async () => {
  vi.spyOn(client.api, 'post').mockRejectedValue(new Error('offline'));
  joinButton({ meetLink: LK });
  await userEvent.click(screen.getByRole('button', { name: 'Join' }));
  const dialog = await screen.findByRole('dialog');
  expect(dialog).toHaveTextContent('Could not open the class here');
  // The real reason is shown, so a blocked join (outside the window, not enrolled) is not a mystery.
  expect(dialog).toHaveTextContent('offline');
});

test('a room error replaces the room with the message', async () => {
  vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: LK, livekit: block } });
  joinButton({ meetLink: LK });
  await userEvent.click(screen.getByRole('button', { name: 'Join' }));
  await userEvent.click(await screen.findByRole('button', { name: 'break' }));
  await waitFor(() => expect(screen.getByRole('dialog')).toHaveTextContent('Could not open the class here'));
  expect(screen.getByRole('dialog')).toHaveTextContent('rtc down');
  expect(screen.queryByTestId('lk-room')).not.toBeInTheDocument();
});

test('closing the dialog removes the room (which leaves the class)', async () => {
  vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: LK, livekit: block } });
  joinButton({ meetLink: LK });
  await userEvent.click(screen.getByRole('button', { name: 'Join' }));
  await screen.findByTestId('lk-room');
  await userEvent.click(screen.getByRole('button', { name: 'Close' }));
  expect(screen.queryByRole('dialog')).not.toBeInTheDocument();
  expect(screen.queryByTestId('lk-room')).not.toBeInTheDocument();
});

test('Start class on a LiveKit class posts /start and opens the room as host inside a dialog', async () => {
  const post = vi.spyOn(client.api, 'post').mockResolvedValue({ data: { livekit: block } });
  const open = vi.spyOn(window, 'open').mockReturnValue(null);
  const { QueryClient, QueryClientProvider } = await import('@tanstack/react-query');
  render(<QueryClientProvider client={new QueryClient()}><StartClassButton id={5} meetLink={LK} title="Algebra" /></QueryClientProvider>);
  await userEvent.click(screen.getByRole('button', { name: 'Start class' }));
  expect(post).toHaveBeenCalledWith('/teacher/live-classes/5/start');
  expect(await screen.findByTestId('lk-room')).toHaveAttribute('data-token', 'a.b.c');
  expect(open).not.toHaveBeenCalled();
});

test('Start class that fails shows the error and no room', async () => {
  vi.spyOn(client.api, 'post').mockRejectedValue(new Error('LiveKit is not set up. Try again later.'));
  const { QueryClient, QueryClientProvider } = await import('@tanstack/react-query');
  render(<QueryClientProvider client={new QueryClient()}><StartClassButton id={5} meetLink={LK} title="Algebra" /></QueryClientProvider>);
  await userEvent.click(screen.getByRole('button', { name: 'Start class' }));
  expect(await screen.findByRole('alert')).toHaveTextContent('LiveKit is not set up');
  expect(screen.queryByTestId('lk-room')).not.toBeInTheDocument();
  expect(screen.queryByRole('link')).not.toBeInTheDocument();
});

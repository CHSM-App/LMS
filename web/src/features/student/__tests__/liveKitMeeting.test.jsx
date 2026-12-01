import { act, render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import * as client from '../../../api/client';
import { JoinLiveButton } from '../JoinLiveButton';
import { MeetLinkAction, StartClassButton } from '../../teacher/ops/MeetLinkAction';
import { isLiveKitLink } from '../../../utils/livekit';

// A tiny stand-in for the LiveKit Room: an event emitter with a state.
import { useEffect } from 'react';

const room = vi.hoisted(() => ({
  props: null,
  fake: {
    state: 'connected',
    h: {},
    on(e, f) { (this.h[e] = this.h[e] || []).push(f); },
    off(e, f) { this.h[e] = (this.h[e] || []).filter((x) => x !== f); },
    emit(e) { (this.h[e] || []).forEach((f) => f()); },
  },
}));
vi.mock('@livekit/components-react', () => ({
  LiveKitRoom: (props) => {
    room.props = props;
    useEffect(() => { if (props.onConnected) props.onConnected(); }, []); // eslint-disable-line react-hooks/exhaustive-deps
    return (
      <div data-testid="lk-room" data-server-url={props.serverUrl} data-token={props.token}>
        <button type="button" onClick={() => props.onError && props.onError(new Error('rtc down'))}>break</button>
        <button type="button" onClick={() => props.onError && props.onError(new Error('Client initiated disconnect'))}>remount</button>
        {props.children}
      </div>
    );
  },
  VideoConference: () => <div data-testid="lk-conference" />,
  useRoomContext: () => room.fake,
}));
vi.mock('@livekit/components-styles', () => ({}));

const LK = 'livekit:lms-0123456789abcdef';
const block = { url: 'wss://lms-test.livekit.cloud', token: 'a.b.c' };

beforeEach(() => { room.props = null; room.fake.state = 'connected'; room.fake.h = {}; });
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

test('a Client initiated disconnect error (the room restarting itself) is not a failure', async () => {
  vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: LK, livekit: block } });
  joinButton({ meetLink: LK });
  await userEvent.click(screen.getByRole('button', { name: 'Join' }));
  await userEvent.click(await screen.findByRole('button', { name: 'remount' }));
  expect(screen.getByTestId('lk-room')).toBeInTheDocument();
  expect(screen.getByRole('dialog')).not.toHaveTextContent('Could not open the class here');
});

test('leaving the room (Leave button) closes the dialog', async () => {
  vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: LK, livekit: block } });
  joinButton({ meetLink: LK });
  await userEvent.click(screen.getByRole('button', { name: 'Join' }));
  await screen.findByTestId('lk-room');
  act(() => { room.fake.state = 'disconnected'; room.fake.emit('disconnected'); });
  await waitFor(() => expect(screen.queryByRole('dialog')).not.toBeInTheDocument());
});

test('a disconnect that reconnects at once (React restarting the room) keeps the class open', async () => {
  vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: LK, livekit: block } });
  joinButton({ meetLink: LK });
  await userEvent.click(screen.getByRole('button', { name: 'Join' }));
  await screen.findByTestId('lk-room');
  act(() => { room.fake.state = 'disconnected'; room.fake.emit('disconnected'); });
  act(() => { room.fake.state = 'connected'; room.fake.emit('connected'); });
  await new Promise((r) => setTimeout(r, 800));
  expect(screen.getByTestId('lk-room')).toBeInTheDocument();
});

const hostDialog = async () => {
  const { QueryClient, QueryClientProvider } = await import('@tanstack/react-query');
  vi.spyOn(client.api, 'post').mockImplementation((url) => Promise.resolve(url.endsWith('/start') ? { data: { livekit: block } } : { data: { status: 'completed' } }));
  render(<QueryClientProvider client={new QueryClient()}><StartClassButton id={5} meetLink={LK} title="Algebra" /></QueryClientProvider>);
  await userEvent.click(screen.getByRole('button', { name: 'Start class' }));
  await screen.findByTestId('lk-room');
};

test('the host can end the class for everyone: confirms, posts /end and closes the dialog', async () => {
  await hostDialog();
  vi.spyOn(window, 'confirm').mockReturnValue(true);
  await userEvent.click(screen.getByRole('button', { name: 'End class for everyone' }));
  expect(client.api.post).toHaveBeenCalledWith('/teacher/live-classes/5/end');
  await waitFor(() => expect(screen.queryByRole('dialog')).not.toBeInTheDocument());
});

test('declining the confirmation does not end the class', async () => {
  await hostDialog();
  vi.spyOn(window, 'confirm').mockReturnValue(false);
  await userEvent.click(screen.getByRole('button', { name: 'End class for everyone' }));
  expect(client.api.post).not.toHaveBeenCalledWith('/teacher/live-classes/5/end');
  expect(screen.getByTestId('lk-room')).toBeInTheDocument();
});

test('when ending fails the reason is shown and the class stays open', async () => {
  await hostDialog();
  client.api.post.mockImplementation((url) => (url.endsWith('/end') ? Promise.reject(new Error('Could not end the class. Try again.')) : Promise.resolve({ data: { livekit: block } })));
  vi.spyOn(window, 'confirm').mockReturnValue(true);
  await userEvent.click(screen.getByRole('button', { name: 'End class for everyone' }));
  expect(await screen.findByText('Could not end the class. Try again.')).toBeInTheDocument();
  expect(screen.getByTestId('lk-room')).toBeInTheDocument();
});

test('a student never sees the End class button', async () => {
  vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: LK, livekit: block } });
  joinButton({ meetLink: LK });
  await userEvent.click(screen.getByRole('button', { name: 'Join' }));
  await screen.findByTestId('lk-room');
  expect(screen.queryByRole('button', { name: 'End class for everyone' })).not.toBeInTheDocument();
});

test('the host page starts the recording once the teacher is in the room', async () => {
  await hostDialog();
  expect(client.api.post).toHaveBeenCalledWith('/teacher/live-classes/5/recording/start');
});

test('a recording that cannot start does not break the class', async () => {
  const { QueryClient, QueryClientProvider } = await import('@tanstack/react-query');
  vi.spyOn(client.api, 'post').mockImplementation((url) => (url.endsWith('/start') ? Promise.resolve({ data: { livekit: block } }) : Promise.reject(new Error('recording down'))));
  render(<QueryClientProvider client={new QueryClient()}><StartClassButton id={5} meetLink={LK} title="Algebra" /></QueryClientProvider>);
  await userEvent.click(screen.getByRole('button', { name: 'Start class' }));
  expect(await screen.findByTestId('lk-room')).toBeInTheDocument();
  expect(screen.getByRole('dialog')).not.toHaveTextContent('Could not open the class here');
});

test('a student joining does not start any recording', async () => {
  const post = vi.spyOn(client.api, 'post').mockResolvedValue({ data: { present: true, meetLink: LK, livekit: block } });
  joinButton({ meetLink: LK });
  await userEvent.click(screen.getByRole('button', { name: 'Join' }));
  await screen.findByTestId('lk-room');
  expect(post).not.toHaveBeenCalledWith(expect.stringContaining('/recording/start'));
});

describe('recording download (teacher list)', () => {
  const finished = async (answer) => {
    const { QueryClient, QueryClientProvider } = await import('@tanstack/react-query');
    const get = vi.spyOn(client.api, 'get').mockResolvedValue({ data: answer });
    render(<QueryClientProvider client={new QueryClient()}><MeetLinkAction liveClass={{ id: 5, topic: 'Algebra', meetLink: LK, status: 'completed' }} /></QueryClientProvider>);
    return get;
  };

  test('a finished LiveKit class shows Download recording instead of Start class', async () => {
    await finished({ status: 'ready', url: 'https://bucket.example/signed' });
    expect(screen.getByRole('button', { name: 'Download recording' })).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: 'Start class' })).not.toBeInTheDocument();
  });

  test('ready: asks for a fresh link and opens it', async () => {
    const get = await finished({ status: 'ready', url: 'https://bucket.example/signed' });
    const open = vi.spyOn(window, 'open').mockReturnValue(null);
    await userEvent.click(screen.getByRole('button', { name: 'Download recording' }));
    expect(get).toHaveBeenCalledWith('/teacher/live-classes/5/recording');
    await waitFor(() => expect(open).toHaveBeenCalledWith('https://bucket.example/signed', '_blank', 'noopener'));
  });

  test('still being prepared: says so and opens nothing', async () => {
    await finished({ status: 'processing' });
    const open = vi.spyOn(window, 'open').mockReturnValue(null);
    await userEvent.click(screen.getByRole('button', { name: 'Download recording' }));
    expect(await screen.findByRole('status')).toHaveTextContent('still being prepared');
    expect(open).not.toHaveBeenCalled();
  });

  test('no recording and a failed recording each say so', async () => {
    await finished({ status: 'none' });
    await userEvent.click(screen.getByRole('button', { name: 'Download recording' }));
    expect(await screen.findByRole('status')).toHaveTextContent('No recording');
  });

  test('a failed recording says so', async () => {
    await finished({ status: 'failed' });
    await userEvent.click(screen.getByRole('button', { name: 'Download recording' }));
    expect(await screen.findByRole('status')).toHaveTextContent('did not work');
  });
});

describe('Start class is offered only while the class can still be started', () => {
  const row = (over) => ({ id: 5, topic: 'Algebra', meetLink: LK, status: 'scheduled', startsAt: new Date(Date.now() + 3600e3).toISOString(), durationMin: 60, ...over });
  const show = async (liveClass) => {
    const { QueryClient, QueryClientProvider } = await import('@tanstack/react-query');
    render(<QueryClientProvider client={new QueryClient()}><MeetLinkAction liveClass={liveClass} /></QueryClientProvider>);
  };

  test('an upcoming class can be started', async () => {
    await show(row());
    expect(screen.getByRole('button', { name: 'Start class' })).toBeInTheDocument();
  });

  test('a cancelled class has no Start class button', async () => {
    await show(row({ status: 'cancelled' }));
    expect(screen.queryByRole('button', { name: 'Start class' })).not.toBeInTheDocument();
  });

  test('a class that is over (end time plus grace has passed) has no Start class button', async () => {
    await show(row({ startsAt: new Date(Date.now() - 3 * 3600e3).toISOString() }));
    expect(screen.queryByRole('button', { name: 'Start class' })).not.toBeInTheDocument();
    expect(screen.getByText('Class is over')).toBeInTheDocument();
  });
});

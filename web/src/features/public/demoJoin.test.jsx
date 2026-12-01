import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { MemoryRouter, Route, Routes } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import * as client from '../../api/client';
import DemoJoinPage from './DemoJoinPage';

vi.mock('../live/LiveKitMeeting', () => ({ default: ({ livekit, host }) => <div>room {livekit.token} {host ? 'host' : 'guest'}</div> }));
afterEach(() => vi.restoreAllMocks());

const open = () => render(
  <QueryClientProvider client={new QueryClient()}>
    <MemoryRouter initialEntries={['/demo/12.abcdefabcdefabcdefabcdefabcdefab']}>
      <Routes><Route path="/demo/:token" element={<DemoJoinPage />} /></Routes>
    </MemoryRouter>
  </QueryClientProvider>,
);
const fail = (status, code, details) => vi.spyOn(client.api, 'post').mockRejectedValue(new client.ApiError(status, 'x', code, details));

test('Join sends the token from the address and opens the room as a guest', async () => {
  const post = vi.spyOn(client.api, 'post').mockResolvedValue({ data: { livekit: { url: 'wss://x', token: 'jwt-1' }, name: 'Asha', course: 'Class 10 Maths' } });
  open();
  await userEvent.click(screen.getByRole('button', { name: 'Join demo' }));
  expect(post).toHaveBeenCalledWith('/public/demo/join', { token: '12.abcdefabcdefabcdefabcdefabcdefab' });
  expect(await screen.findByText('room jwt-1 guest')).toBeInTheDocument();
});

test('too early: says when the demo starts', async () => {
  fail(409, 'DEMO_NOT_OPEN', { startsAt: '2099-05-01T04:30:00Z' });
  open();
  await userEvent.click(screen.getByRole('button', { name: 'Join demo' }));
  expect(await screen.findByRole('alert')).toHaveTextContent(/has not started yet/);
});

test('over, unavailable and invalid links each get their own message', async () => {
  for (const [args, text] of [
    [[409, 'DEMO_OVER'], /demo is over/],
    [[409, 'START_UNAVAILABLE'], /not available right now/],
    [[404, undefined], /link is not valid/],
  ]) {
    vi.restoreAllMocks();
    fail(...args);
    const { unmount } = open();
    await userEvent.click(screen.getByRole('button', { name: 'Join demo' }));
    await waitFor(() => expect(screen.getByRole('alert')).toHaveTextContent(text));
    unmount();
  }
});

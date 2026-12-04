import { render, screen } from '@testing-library/react';
import { MemoryRouter, Route, Routes } from 'react-router-dom';
import LiveRoomPage from './LiveRoomPage';

vi.mock('../live/LiveKitMeeting', () => ({ default: ({ livekit, host }) => <div>room {livekit.url} {livekit.token} {host ? 'host' : 'guest'}</div> }));

const open = (hash) => {
  window.location.hash = hash;
  return render(
    <MemoryRouter initialEntries={['/live-room']}>
      <Routes><Route path="/live-room" element={<LiveRoomPage />} /></Routes>
    </MemoryRouter>,
  );
};

afterEach(() => { window.location.hash = ''; });

test('opens the room as a guest from the url and token in the address fragment', async () => {
  open('#url=wss%3A%2F%2Flk.example&token=jwt-1&title=Maths');
  expect(await screen.findByText('room wss://lk.example jwt-1 guest')).toBeInTheDocument();
});

test('a link without a token shows a message and no room', () => {
  open('#url=wss%3A%2F%2Flk.example');
  expect(screen.getByRole('alert')).toBeInTheDocument();
  expect(screen.queryByText(/^room /)).not.toBeInTheDocument();
});

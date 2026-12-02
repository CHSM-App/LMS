import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import * as client from '../../../api/client';
import TeacherDashboard from './TeacherDashboard';

vi.mock('../../../app/AuthProvider', () => ({ useAuth: () => ({ user: { name: 'Suresh' } }) }));

const base = { pendingDemoRequests: 0, pendingEnrollments: 0, openDoubts: 0, activeStudents: 0, todaysClasses: [] };

function show(setup) {
  vi.spyOn(client.api, 'get').mockResolvedValue({ data: { ...base, setup } });
  const qc = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(
    <QueryClientProvider client={qc}><MemoryRouter><TeacherDashboard /></MemoryRouter></QueryClientProvider>,
  );
}

afterEach(() => vi.restoreAllMocks());

test('a new teacher sees the Get started checklist with both steps linking to where to do them', async () => {
  show({ profileDone: false, hasCourse: false });
  expect(await screen.findByText('Get started')).toBeInTheDocument();
  expect(screen.getByText('0 of 2 done')).toBeInTheDocument();
  expect(screen.getByRole('link', { name: /Set up your public profile/ })).toHaveAttribute('href', '/teacher/profile');
  expect(screen.getByRole('link', { name: /Publish your first course/ })).toHaveAttribute('href', '/teacher/courses');
});

test('finished steps are ticked and counted', async () => {
  show({ profileDone: true, hasCourse: false });
  expect(await screen.findByText('1 of 2 done')).toBeInTheDocument();
  expect(screen.getAllByText('Done')).toHaveLength(1);
});

test('the checklist disappears once both steps are done', async () => {
  show({ profileDone: true, hasCourse: true });
  await screen.findByText(/Hello/);
  expect(screen.queryByText('Get started')).not.toBeInTheDocument();
});

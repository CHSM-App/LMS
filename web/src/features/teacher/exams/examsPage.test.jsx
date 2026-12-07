import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { MemoryRouter } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import * as client from '../../../api/client';
import ExamsPage from './ExamsPage';

afterEach(() => vi.restoreAllMocks());

test('exams page starts on the first course and lists its exams as cards', async () => {
  vi.spyOn(client.api, 'get').mockImplementation(async (path) => {
    if (path === '/teacher/courses') return { data: [{ id: 3, title: 'Class 10 Maths', modules: [] }] };
    if (path === '/teacher/courses/3/exams') return { data: [{ id: 9, title: 'Unit Test 1', category: 'unit_test_1', mode: 'mock', weightage: 20, status: 'published', attemptCount: 3 }] };
    return { data: [] };
  });
  const qc = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(<QueryClientProvider client={qc}><MemoryRouter><ExamsPage /></MemoryRouter></QueryClientProvider>);
  expect(await screen.findByRole('link', { name: 'Unit Test 1' })).toBeInTheDocument();
  expect(screen.getByRole('link', { name: /results/i })).toHaveAttribute('href', '/teacher/exams/9/results');
});

test('final results tab shows summary tiles and a progress bar per exam', async () => {
  vi.spyOn(client.api, 'get').mockImplementation(async (path) => {
    if (path === '/teacher/courses') return { data: [{ id: 3, title: 'Class 10 Maths', modules: [] }] };
    if (path === '/teacher/courses/3/final-results') return { data: [{ studentPublicId: 's1', studentName: 'Rohan Kulkarni', weightedPct: 93, passed: true, exams: [{ examId: 1, category: 'unit_test_1', weightage: 20, attempted: true, pct: 100 }] }] };
    return { data: [] };
  });
  const qc = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(<QueryClientProvider client={qc}><MemoryRouter><ExamsPage /></MemoryRouter></QueryClientProvider>);
  await userEvent.click(await screen.findByRole('tab', { name: /final results/i }));
  expect(await screen.findByText('Rohan Kulkarni')).toBeInTheDocument();
  expect(screen.getAllByRole('progressbar')).toHaveLength(2);
  expect(screen.getByText('93%', { selector: 'strong' })).toBeInTheDocument();
});

import { render, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ToastProvider } from '../../../../components';
import * as client from '../../../../api/client';
import { CurriculumTab } from '../CurriculumTab';

function wrap(ui) {
  const qc = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(<QueryClientProvider client={qc}><ToastProvider>{ui}</ToastProvider></QueryClientProvider>);
}
afterEach(() => vi.restoreAllMocks());

const mod = (id, name) => ({ id, name, contents: [] });
function mockTree(subjects) {
  vi.spyOn(client.api, 'get').mockImplementation(async (path) => (path.endsWith('/curriculum') ? { data: { subjects } } : { data: {} }));
}

test('a new course shows Course > Module > Lesson: no Add subject, just Add module', async () => {
  mockTree([]);
  wrap(<CurriculumTab courseId={7} courseTitle="CSS Basics" />);
  expect(await screen.findByRole('button', { name: 'Add module' })).toBeInTheDocument();
  expect(screen.queryByRole('button', { name: 'Add subject' })).not.toBeInTheDocument();
});

test('the first module quietly creates the hidden subject named after the course', async () => {
  mockTree([]);
  const post = vi.spyOn(client.api, 'post').mockImplementation(async (path) => (path.endsWith('/subjects') ? { data: { id: 99 } } : { data: {} }));
  wrap(<CurriculumTab courseId={7} courseTitle="CSS Basics" />);
  await userEvent.click(await screen.findByRole('button', { name: 'Add module' }));
  const dialog = await screen.findByRole('dialog');
  await userEvent.type(within(dialog).getByLabelText(/name/i), 'Layout');
  await userEvent.click(within(dialog).getByRole('button', { name: 'Save changes' }));
  await waitFor(() => expect(post).toHaveBeenCalledTimes(2));
  expect(post.mock.calls[0]).toEqual(['/teacher/courses/7/subjects', { name: 'CSS Basics' }]);
  expect(post.mock.calls[1]).toEqual(['/teacher/subjects/99/modules', { name: 'Layout', description: null }]);
});

test('a course with one subject hides the subject: modules show straight away', async () => {
  mockTree([{ id: 1, name: 'CSS Basics', modules: [mod(10, 'Layout')] }]);
  wrap(<CurriculumTab courseId={7} courseTitle="CSS Basics" />);
  expect(await screen.findByText('Layout')).toBeInTheDocument();
  expect(screen.queryByText('CSS Basics')).not.toBeInTheDocument();
  expect(screen.queryByRole('button', { name: 'Add subject' })).not.toBeInTheDocument();
  expect(screen.getAllByRole('button', { name: 'Add module' })).toHaveLength(1);
});

test('an older course with several subjects still shows them', async () => {
  mockTree([{ id: 1, name: 'Physics', modules: [mod(10, 'Motion')] }, { id: 2, name: 'Maths', modules: [mod(11, 'Algebra')] }]);
  wrap(<CurriculumTab courseId={7} courseTitle="PCM" />);
  expect(await screen.findByText('Physics')).toBeInTheDocument();
  expect(screen.getByText('Maths')).toBeInTheDocument();
  expect(screen.getByRole('button', { name: 'Add subject' })).toBeInTheDocument();
});

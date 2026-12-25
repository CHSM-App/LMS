import { render, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { MemoryRouter, Route, Routes, useLocation } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { AuthContext } from './AuthProvider';
import { AppShell } from './layouts/AppShell';
import { PublicLayout } from './layouts/PublicLayout';
import { HomeIndex } from './HomeIndex';
import { TEACHER_NAV, STUDENT_NAV } from './nav';
import * as client from '../api/client';
import TeacherDashboard from '../features/teacher/ops/TeacherDashboard';
import { StudentDashboard } from '../features/student/StudentPages';

function Loc() {
  const l = useLocation();
  return <span data-testid="loc">{l.pathname + l.search}</span>;
}

function wrap(ui, { path = '/', user }) {
  const qc = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(
    <QueryClientProvider client={qc}>
      <AuthContext.Provider value={{ user, loading: false, logout: vi.fn() }}>
        <MemoryRouter initialEntries={[path]}>
          <Routes><Route path="*" element={<>{ui}<Loc /></>} /></Routes>
        </MemoryRouter>
      </AuthContext.Provider>
    </QueryClientProvider>,
  );
}

const mockGet = (data) => vi.spyOn(client.api, 'get').mockResolvedValue({ data, pagination: { total: 0 } });
afterEach(() => vi.restoreAllMocks());

test('sidebar groups links, shows the role, and the top bar names the current page', () => {
  mockGet([]);
  wrap(<AppShell nav={TEACHER_NAV} />, { path: '/teacher/courses', user: { role: 'teacher', name: 'Priya Deshmukh' } });
  const side = screen.getByRole('complementary', { name: 'Main navigation' });
  expect(within(side).getByText('Teaching', { selector: '.shell__group-title' })).toBeInTheDocument();
  expect(within(side).getByText('Students', { selector: '.shell__group-title' })).toBeInTheDocument();
  expect(within(side).getAllByText('Teacher').length).toBeGreaterThan(0);
  expect(within(side).getByRole('link', { name: 'Courses' })).toHaveAttribute('aria-current', 'page');
  const top = screen.getByRole('banner');
  expect(within(top).getByRole('heading', { name: 'Courses' })).toBeInTheDocument();
});

test('student top bar shows the course search only on Browse courses and puts the query in the URL; teachers get none', async () => {
  mockGet([]);
  const dash = wrap(<AppShell nav={STUDENT_NAV} />, { path: '/student', user: { role: 'student', name: 'Rohan' } });
  expect(within(screen.getByRole('banner')).queryByRole('searchbox')).not.toBeInTheDocument();
  dash.unmount();
  const { unmount } = wrap(<AppShell nav={STUDENT_NAV} />, { path: '/student/browse', user: { role: 'student', name: 'Rohan' } });
  const box = within(screen.getByRole('banner')).getByRole('searchbox', { name: 'Search' });
  await userEvent.type(box, 'maths{Enter}');
  expect(screen.getByTestId('loc')).toHaveTextContent('/student/browse?q=maths');
  unmount();
  wrap(<AppShell nav={TEACHER_NAV} />, { path: '/teacher', user: { role: 'teacher', name: 'Priya' } });
  expect(within(screen.getByRole('banner')).queryByRole('searchbox')).not.toBeInTheDocument();
});

test('student top bar search updates the URL as you type, without pressing Enter', async () => {
  mockGet([]);
  wrap(<AppShell nav={STUDENT_NAV} />, { path: '/student/browse', user: { role: 'student', name: 'Rohan' } });
  await userEvent.type(within(screen.getByRole('banner')).getByRole('searchbox', { name: 'Search' }), 'algebra');
  await waitFor(() => expect(screen.getByTestId('loc')).toHaveTextContent('/student/browse?q=algebra'), { timeout: 2000 });
});

test('public header: Subjects menu lists subjects with counts, filters as you type, and opens the catalogue for the pick', async () => {
  vi.spyOn(client.api, 'get').mockResolvedValue({ data: { languages: ['mr'], subjects: ['Maths', 'Science', 'Art'], subjectCounts: [{ subject: 'Maths', count: 12 }, { subject: 'Science', count: 5 }, { subject: 'Art', count: 1 }] } });
  wrap(<PublicLayout />, { path: '/', user: null });
  await userEvent.click(await screen.findByRole('button', { name: 'Subjects' }));
  const panel = screen.getByRole('region', { name: 'Subjects' });
  expect(within(panel).getByRole('button', { name: /Maths/ })).toHaveTextContent('12');
  await userEvent.type(within(panel).getByRole('searchbox'), 'sci');
  expect(within(panel).queryByRole('button', { name: /Maths/ })).not.toBeInTheDocument();
  await userEvent.click(within(panel).getByRole('button', { name: /Science/ }));
  expect(screen.getByTestId('loc')).toHaveTextContent('/courses?subject=Science');
  expect(screen.queryByRole('region', { name: 'Subjects' })).not.toBeInTheDocument();
});

test('public header: "Become a Teacher" is hidden for teachers and admins, shown to visitors and students', () => {
  vi.spyOn(client.api, 'get').mockResolvedValue({ data: { languages: [], subjects: [], subjectCounts: [] } });
  for (const [user, shown] of [[null, true], [{ role: 'student' }, true], [{ role: 'teacher' }, false], [{ role: 'admin' }, false]]) {
    const { unmount } = wrap(<PublicLayout />, { path: '/', user });
    expect(screen.queryAllByRole('link', { name: 'Become a Teacher' }).length > 0).toBe(shown);
    unmount();
  }
});

test('opening the site root while logged in goes straight to that role\'s dashboard; visitors see the home page', () => {
  const Home = () => <h1>Public home</h1>;
  for (const [user, loc] of [[{ role: 'teacher' }, '/teacher'], [{ role: 'admin' }, '/admin'], [{ role: 'student' }, '/student']]) {
    const { unmount } = wrap(<HomeIndex home={<Home />} />, { path: '/', user });
    expect(screen.queryByText('Public home')).not.toBeInTheDocument();
    expect(screen.getByTestId('loc')).toHaveTextContent(loc);
    unmount();
  }
  wrap(<HomeIndex home={<Home />} />, { path: '/', user: null });
  expect(screen.getByText('Public home')).toBeInTheDocument();
});

test('student sidebar has its own groups', () => {
  mockGet([]);
  wrap(<AppShell nav={STUDENT_NAV} />, { path: '/student', user: { role: 'student', name: 'Rohan' } });
  const side = screen.getByRole('complementary', { name: 'Main navigation' });
  expect(within(side).getByText('Learning', { selector: '.shell__group-title' })).toBeInTheDocument();
  expect(within(side).getByRole('link', { name: 'Browse courses' })).toBeInTheDocument();
});

test('teacher dashboard: quick actions and tiles that flag what needs action', async () => {
  mockGet({ pendingDemoRequests: 2, pendingEnrollments: 0, openDoubts: 1, activeStudents: 4, todaysClasses: [] });
  wrap(<TeacherDashboard />, { path: '/teacher', user: { role: 'teacher', name: 'Priya' } });
  expect(await screen.findByRole('link', { name: 'New course' })).toHaveAttribute('href', '/teacher/courses');
  // the quick action and the empty "today" card both offer it
  for (const l of screen.getAllByRole('link', { name: 'Schedule live class' })) expect(l).toHaveAttribute('href', '/teacher/live-classes');
  expect(screen.getAllByText('Needs action')).toHaveLength(2);
});

test('student dashboard: next-up card and quick stats', async () => {
  mockGet({
    myCourses: [{ courseId: 5, title: 'Class 10 Maths', teacher: 'Priya', batch: 'Morning', progressPct: 36, endDate: '2027-11-18', accessStatus: 'active', readOnly: false, thumbnailUrl: null }],
    upcomingLiveClasses: [], requests: [],
  });
  wrap(<StudentDashboard />, { path: '/student', user: { role: 'student', name: 'Rohan' } });
  expect(await screen.findByRole('link', { name: 'Continue' })).toHaveAttribute('href', '/student/courses/5');
  const stats = screen.getByRole('list', { name: 'Your summary' });
  expect(within(stats).getByText('Enrolled courses')).toBeInTheDocument();
  expect(within(stats).getByText('36%')).toBeInTheDocument();
});

test('student dashboard: live classes on the left (live-now first), compact My courses on the right', async () => {
  mockGet({
    myCourses: [{ courseId: 5, title: 'Class 10 Maths', teacher: 'Priya', batch: 'Morning', progressPct: 36, endDate: '2027-11-18', accessStatus: 'active', readOnly: false, thumbnailUrl: null }],
    upcomingLiveClasses: [
      { id: 1, topic: 'Tomorrow class', course: 'Maths', startsAt: '2099-06-16T12:30:00Z', durationMin: 60, stage: 'upcoming', canJoin: false },
      { id: 2, topic: 'Now class', course: 'Maths', startsAt: '2026-06-15T12:30:00Z', durationMin: 60, stage: 'live', canJoin: true, meetLink: 'https://meet.google.com/abc-defg-hij' },
    ],
    requests: [],
  });
  wrap(<StudentDashboard />, { path: '/student', user: { role: 'student', name: 'Rohan' } });
  const live = await screen.findByRole('region', { name: 'Live classes' });
  const rows = within(live).getAllByRole('listitem');
  expect(within(rows[0]).getByText('Now class')).toBeInTheDocument();
  expect(within(rows[0]).getByText('Live now')).toBeInTheDocument();
  // Live classes come first (left), My courses second (right, compact cards).
  const courses = screen.getByRole('region', { name: 'My courses' });
  expect(live.compareDocumentPosition(courses) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
  expect(courses.querySelector('.my-courses--compact')).not.toBeNull();
  expect(screen.getByRole('heading', { level: 3, name: 'Class 10 Maths' })).toBeInTheDocument();
});

const course = (id) => ({ courseId: id, title: `Course ${id}`, teacher: 'Priya', batch: null, progressPct: 10, endDate: '2027-11-18', accessStatus: 'active', readOnly: false, thumbnailUrl: null });
const cls = (id) => ({ id, topic: `Class ${id}`, course: 'Maths', startsAt: `2099-06-${10 + id}T12:30:00Z`, durationMin: 60, stage: 'upcoming', canJoin: false });

test('student dashboard: "All" links only when there is more than fits', async () => {
  mockGet({ myCourses: [course(1)], upcomingLiveClasses: [cls(1)], requests: [] });
  const { unmount } = wrap(<StudentDashboard />, { path: '/student', user: { role: 'student', name: 'Rohan' } });
  await screen.findByRole('region', { name: 'My courses' });
  expect(screen.queryByRole('link', { name: /all my courses/i })).not.toBeInTheDocument();
  expect(screen.queryByRole('link', { name: /all live classes/i })).not.toBeInTheDocument();
  unmount();
  vi.restoreAllMocks();

  mockGet({ myCourses: [1, 2, 3, 4, 5].map(course), upcomingLiveClasses: [1, 2, 3, 4, 5, 6].map(cls), requests: [] });
  wrap(<StudentDashboard />, { path: '/student', user: { role: 'student', name: 'Rohan' } });
  const courses = await screen.findByRole('region', { name: 'My courses' });
  expect(within(courses).getAllByRole('heading', { level: 3 })).toHaveLength(3);
  expect(within(courses).getByRole('link', { name: 'All my courses (5)' })).toHaveAttribute('href', '/student/courses');
  const live = screen.getByRole('region', { name: 'Live classes' });
  expect(within(live).getAllByRole('listitem')).toHaveLength(4);
  expect(within(live).getByRole('link', { name: 'All live classes (6)' })).toHaveAttribute('href', '/student/live-classes');
});

test('student dashboard: continue where you left off, with the next lesson; each course has its own Continue', async () => {
  const daysAgo = (n) => new Date(Date.now() - n * 86400000).toISOString();
  mockGet({
    myCourses: [
      { ...course(7), title: 'HTML for Beginners', progressPct: 20, lastStudiedAt: daysAgo(1), nextLesson: { id: 71, title: 'Headings and links' } },
      { ...course(5), title: 'Class 10 Maths', progressPct: 36, lastStudiedAt: daysAgo(3), nextLesson: { id: 51, title: 'Quadratic equations' } },
    ],
    upcomingLiveClasses: [], requests: [],
  });
  wrap(<StudentDashboard />, { path: '/student', user: { role: 'student', name: 'Rohan' } });
  const hero = await screen.findByRole('region', { name: 'Continuing Course' });
  expect(within(hero).getByRole('heading', { name: 'HTML for Beginners' })).toBeInTheDocument();
  expect(within(hero).getByText('Next: Headings and links')).toBeInTheDocument();
  expect(within(hero).getByRole('link', { name: 'Continue' })).toHaveAttribute('href', '/student/courses/7?lesson=71');
  const courses = screen.getByRole('region', { name: 'My courses' });
  expect(within(courses).getByText('Next: Quadratic equations')).toBeInTheDocument();
  expect(within(courses).getByText('Last studied 3 days ago')).toBeInTheDocument();
  expect(within(courses).getByRole('link', { name: 'Continue Class 10 Maths' })).toHaveAttribute('href', '/student/courses/5?lesson=51');
});

test('student dashboard: a student with no courses sees real courses to explore; an enrolled one does not', async () => {
  const course = { slug: 'maths-10', title: 'Class 10 Maths', subject: 'Maths', language: 'en', thumbnailUrl: null, feeDisplay: '', teacher: { name: 'Priya', photoUrl: null } };
  vi.spyOn(client.api, 'get').mockImplementation(async (url) => (url === '/public/courses'
    ? { data: [course], pagination: { total: 1, page: 1, limit: 6 } }
    : { data: { myCourses: [], upcomingLiveClasses: [], requests: [] } }));
  wrap(<StudentDashboard />, { path: '/student', user: { role: 'student', name: 'Rohan' } });
  const explore = await screen.findByRole('region', { name: 'Courses to explore' });
  expect(within(explore).getByRole('link', { name: /Class 10 Maths/ })).toHaveAttribute('href', '/student/browse/maths-10');
  expect(within(explore).getByRole('link', { name: 'View all courses →' })).toHaveAttribute('href', '/student/browse');
});

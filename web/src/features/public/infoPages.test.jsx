import { render, screen, within } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { AuthContext } from '../../app/AuthProvider';
import { PublicLayout } from '../../app/layouts/PublicLayout';
import * as client from '../../api/client';
import { AboutPage, ContactPage, FaqPage } from './InfoPages';

function wrap(ui, path = '/') {
  const qc = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(
    <QueryClientProvider client={qc}>
      <AuthContext.Provider value={{ user: null, loading: false }}>
        <MemoryRouter initialEntries={[path]}>{ui}</MemoryRouter>
      </AuthContext.Provider>
    </QueryClientProvider>,
  );
}

beforeEach(() => {
  vi.spyOn(client.api, 'get').mockResolvedValue({ success: true, data: { supportContact: 'help@school.example' } });
});
afterEach(() => vi.restoreAllMocks());

test('footer links to About, Contact, FAQ, Terms and Privacy', () => {
  wrap(<PublicLayout />);
  const footer = within(screen.getByRole('contentinfo'));
  expect(footer.getByRole('link', { name: 'About us' })).toHaveAttribute('href', '/about');
  expect(footer.getByRole('link', { name: 'Contact us' })).toHaveAttribute('href', '/contact');
  expect(footer.getByRole('link', { name: 'FAQ' })).toHaveAttribute('href', '/faq');
  expect(footer.getByRole('link', { name: 'Terms of Use' })).toHaveAttribute('href', '/terms');
  expect(footer.getByRole('link', { name: 'Privacy Policy' })).toHaveAttribute('href', '/privacy');
});

test('About page has one h1', () => {
  wrap(<AboutPage />);
  expect(screen.getByRole('heading', { level: 1, name: 'About us' })).toBeInTheDocument();
});

test('Contact page shows the support email as a mailto link', async () => {
  wrap(<ContactPage />);
  expect(screen.getByRole('heading', { level: 1, name: 'Contact us' })).toBeInTheDocument();
  expect(await screen.findByRole('link', { name: 'help@school.example' })).toHaveAttribute('href', 'mailto:help@school.example');
});

test('Contact page shows a WhatsApp link when the support contact is a number', async () => {
  client.api.get.mockResolvedValue({ success: true, data: { supportContact: '+919876543210' } });
  wrap(<ContactPage />);
  expect(await screen.findByRole('link', { name: '+919876543210' })).toHaveAttribute('href', 'https://wa.me/919876543210');
});

test('FAQ lists questions that open to show the answer', () => {
  wrap(<FaqPage />);
  expect(screen.getByRole('heading', { level: 1, name: 'Frequently asked questions' })).toBeInTheDocument();
  expect(screen.getAllByText(/\?$/).length).toBeGreaterThanOrEqual(6);
  expect(screen.getByRole('link', { name: 'Delete your account' })).toHaveAttribute('href', '/account/delete-info');
});

test('legal and info pages get a simple header: brand, language and login only, without the catalogue menus', () => {
  for (const path of ['/terms', '/privacy', '/account/delete-info', '/about', '/contact', '/faq']) {
    const { unmount } = wrap(<PublicLayout />, path);
    const header = within(screen.getByRole('banner'));
    expect(header.getByRole('link', { name: '← Back to home' })).toHaveAttribute('href', '/');
    expect(header.getByRole('link', { name: 'LMS' })).toHaveAttribute('href', '/');
    expect(header.getByRole('link', { name: 'Log in' })).toBeInTheDocument();
    expect(header.queryByRole('searchbox')).not.toBeInTheDocument();
    expect(header.queryByRole('link', { name: 'Browse courses' })).not.toBeInTheDocument();
    expect(header.queryByRole('button', { name: 'Subjects' })).not.toBeInTheDocument();
    unmount();
  }
});

test('the home page keeps the full header', async () => {
  client.api.get.mockResolvedValue({ data: { languages: ['mr'], subjects: ['Maths'], subjectCounts: [{ subject: 'Maths', count: 1 }] } });
  wrap(<PublicLayout />, '/');
  const header = within(screen.getByRole('banner'));
  expect(header.getByRole('link', { name: 'Browse courses' })).toBeInTheDocument();
  expect(await header.findByRole('button', { name: 'Subjects' })).toBeInTheDocument();
});

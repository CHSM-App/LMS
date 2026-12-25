import { render, screen, within } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import * as client from '../../api/client';
import LegalPage from './LegalPage';

const md = '# Terms of Use\n\n_Last updated: December 2026._\n\n## 1. Meanings\n- **Student** means a learner.\n\n## 2. Your account\nNever share your OTP.\n';

function show(doc) {
  vi.spyOn(client.api, 'get').mockResolvedValue({ success: true, data: { markdown: md, version: '1.1' } });
  render(
    <QueryClientProvider client={new QueryClient({ defaultOptions: { queries: { retry: false } } })}>
      <MemoryRouter><LegalPage doc={doc} /></MemoryRouter>
    </QueryClientProvider>,
  );
}

afterEach(() => vi.restoreAllMocks());

test('a legal page has a contents list that jumps to each section', async () => {
  show('terms');
  const toc = within(await screen.findByRole('navigation', { name: 'Contents' }));
  expect(toc.getByRole('link', { name: 'Meanings' })).toHaveAttribute('href', '#1-meanings');
  expect(toc.getByRole('link', { name: 'Your account' })).toHaveAttribute('href', '#2-your-account');
  expect(screen.getByRole('heading', { level: 2, name: '2. Your account' })).toHaveAttribute('id', '2-your-account');
});

test('tabs switch between Privacy Policy and Terms of Use and mark the current one', async () => {
  show('terms');
  const tabs = within(await screen.findByRole('navigation', { name: 'Legal documents' }));
  expect(tabs.getByRole('link', { name: 'Privacy Policy' })).toHaveAttribute('href', '/privacy');
  expect(tabs.getByRole('link', { name: 'Terms of Use' })).toHaveAttribute('aria-current', 'page');
  expect(screen.getByText('Version 1.1')).toBeInTheDocument();
});

import { fireEvent, render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { useState } from 'react';
import { DateField } from './DateField';

function Harness({ initial = '', withTime = false, spy }) {
  const [v, setV] = useState(initial);
  return <DateField label="When" withTime={withTime} value={v} onChange={(e) => { spy(e.target.value); setV(e.target.value); }} />;
}

test('picking a day sets YYYY-MM-DD and closes the centred dialog', async () => {
  const spy = vi.fn();
  render(<Harness initial="2026-12-07" spy={spy} />);
  await userEvent.click(screen.getByRole('button', { name: /when/i }));
  await userEvent.click(screen.getByRole('button', { name: '15' }));
  expect(spy).toHaveBeenLastCalledWith('2026-12-15');
  expect(screen.queryByRole('dialog')).toBeNull();
});

test('tapping the month then the year jumps the calendar there', async () => {
  const spy = vi.fn();
  render(<Harness initial="2026-12-07" spy={spy} />);
  await userEvent.click(screen.getByRole('button', { name: /when/i }));
  await userEvent.click(screen.getByRole('button', { name: /^month$/i }));
  await userEvent.click(screen.getByRole('button', { name: 'Feb' }));
  await userEvent.click(screen.getByRole('button', { name: /^year$/i }));
  await userEvent.click(screen.getByRole('button', { name: '2028' }));
  await userEvent.click(screen.getByRole('button', { name: '14' }));
  expect(spy).toHaveBeenLastCalledWith('2028-02-14');
});

test('Clear empties the value', async () => {
  const spy = vi.fn();
  render(<Harness initial="2026-12-07" spy={spy} />);
  await userEvent.click(screen.getByRole('button', { name: /when/i }));
  await userEvent.click(screen.getByRole('button', { name: /clear/i }));
  expect(spy).toHaveBeenLastCalledWith('');
});

test('with time: day first, then the clock — hour click moves on to minutes; any minute, AM/PM; stored 24h', async () => {
  const spy = vi.fn();
  render(<Harness withTime spy={spy} />);
  await userEvent.click(screen.getByRole('button', { name: /when/i }));
  await userEvent.click(screen.getByRole('button', { name: '15' }));
  expect(spy).toHaveBeenLastCalledWith(expect.stringMatching(/-15T10:00$/));
  const dial = screen.getByRole('img', { name: /clock/i });
  fireEvent.click(dial, { clientX: 50, clientY: 0 }); // 3 o'clock → hour 3, then minutes
  expect(spy).toHaveBeenLastCalledWith(expect.stringMatching(/-15T03:00$/));
  await userEvent.click(screen.getByRole('button', { name: '+1' }));
  expect(spy).toHaveBeenLastCalledWith(expect.stringMatching(/-15T03:01$/));
  fireEvent.click(dial, { clientX: 0, clientY: 50 }); // 6 o'clock on the minute dial → :30
  expect(spy).toHaveBeenLastCalledWith(expect.stringMatching(/-15T03:30$/));
  await userEvent.click(screen.getByRole('button', { name: 'PM' }));
  expect(spy).toHaveBeenLastCalledWith(expect.stringMatching(/-15T15:30$/));
  await userEvent.click(screen.getByRole('button', { name: /done/i }));
  expect(screen.queryByRole('dialog')).toBeNull();
});

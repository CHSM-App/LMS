import { ensureRandomUUID } from './randomUUID';

test('adds crypto.randomUUID when the page is not a secure context', () => {
  const fake = { getRandomValues: (a) => { for (let i = 0; i < a.length; i += 1) a[i] = (i * 37 + 11) % 256; return a; } };
  ensureRandomUUID(fake);
  const id = fake.randomUUID();
  expect(id).toMatch(/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/);
});

test('keeps the browser own crypto.randomUUID', () => {
  const own = () => 'own';
  const fake = { randomUUID: own, getRandomValues: (a) => a };
  ensureRandomUUID(fake);
  expect(fake.randomUUID).toBe(own);
});

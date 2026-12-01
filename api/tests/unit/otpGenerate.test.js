jest.mock('../../src/config/env', () => ({ config: jest.fn() }));
const { config } = require('../../src/config/env');
const { generate, usesFixedCode } = require('../../src/services/otp.service');

test('uses the fixed code when configured', () => {
  config.mockReturnValue({ otpFixedCode: '123456', otpFixedRange: null });
  expect(generate('+919812345678')).toBe('123456');
});
test('random 6-digit code otherwise', () => {
  config.mockReturnValue({ otpFixedCode: null, otpFixedRange: null });
  expect(generate('+919812345678')).toMatch(/^\d{6}$/);
});
describe('fixed code limited to a mobile range', () => {
  beforeEach(() => config.mockReturnValue({ otpFixedCode: '123456', otpFixedRange: { from: 919999900000, to: 919999900010 } }));
  test('numbers inside the range (both ends included) get the fixed code', () => {
    expect(generate('+919999900000')).toBe('123456');
    expect(generate('+919999900005')).toBe('123456');
    expect(generate('+919999900010')).toBe('123456');
    expect(usesFixedCode('+919999900003')).toBe(true);
  });
  test('numbers outside the range get a random code', () => {
    expect(usesFixedCode('+919999900011')).toBe(false);
    expect(usesFixedCode('+919130526594')).toBe(false);
    expect(generate('+919130526594')).toMatch(/^\d{6}$/);
  });
});

// OTP over WhatsApp through the Meta Cloud API. Enabled with OTP_PROVIDER=meta.
// Env: WHATSAPP_TOKEN, WHATSAPP_PHONE_NUMBER_ID, optional WA_API_VERSION (default v25.0),
// WHATSAPP_TEMPLATE_OTP (approved Authentication template name, default qless_otp) and
// WHATSAPP_OTP_LANG (template language code, default en_US).
// qless_otp: body {{1}} = code, {{2}} = purpose label (e.g. Login), plus a Copy code button that also takes the code.
// Errors never include the token or the code.
const label = (purpose) => String(purpose || 'login').replace(/^./, (c) => c.toUpperCase());

module.exports = {
  name: 'meta',
  async send(mobile, code, purpose = 'login') {
    const token = process.env.WHATSAPP_TOKEN;
    if (!token) throw new Error('WHATSAPP_TOKEN is not set');
    const phoneId = process.env.WHATSAPP_PHONE_NUMBER_ID;
    if (!phoneId) throw new Error('WHATSAPP_PHONE_NUMBER_ID is not set');
    const version = process.env.WA_API_VERSION || 'v25.0';
    const res = await fetch(`https://graph.facebook.com/${version}/${phoneId}/messages`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        messaging_product: 'whatsapp',
        to: mobile.replace(/\D/g, ''),
        type: 'template',
        template: {
          name: process.env.WHATSAPP_TEMPLATE_OTP || 'qless_otp',
          language: { code: process.env.WHATSAPP_OTP_LANG || 'en_US' },
          components: [
            { type: 'body', parameters: [{ type: 'text', text: code }, { type: 'text', text: label(purpose) }] },
            { type: 'button', sub_type: 'url', index: '0', parameters: [{ type: 'text', text: code }] },
          ],
        },
      }),
      signal: AbortSignal.timeout(10000),
    });
    if (!res.ok) {
      // Meta's own error text (e.g. "(#131030) Recipient not in allowed list") helps tracing; it never holds the token or the code.
      const body = await res.json().catch(() => ({}));
      const reason = String(body?.error?.message || '').split(code).join('***');
      throw new Error(`WhatsApp API responded ${res.status}${reason ? `: ${reason}` : ''}`);
    }
  },
};

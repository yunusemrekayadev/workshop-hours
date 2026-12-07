import { fixtureEmails, fixturePassword, loadLocalApi } from './local-api.mjs';

const api = loadLocalApi();
for (const email of fixtureEmails) {
  const created = await api.request('/auth/v1/admin/users', {
    method: 'POST',
    admin: true,
    body: { email, password: fixturePassword, email_confirm: true },
  });
  if (!created.ok && created.body?.error_code !== 'email_exists' &&
      created.body?.error_code !== 'user_already_exists') {
    throw new Error(`Could not set up local member: ${created.status}`);
  }
  await api.signIn(email);
}
console.log('Local workshop member accounts are ready.');

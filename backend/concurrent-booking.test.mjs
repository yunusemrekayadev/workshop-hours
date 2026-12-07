import assert from 'node:assert/strict';
import { test } from 'node:test';

import { fixtureEmails, loadLocalApi } from './local-api.mjs';

test('two signed-in members racing for one machine can only create one reservation', async () => {
  const { request, signIn } = loadLocalApi();
  const tokens = await Promise.all(fixtureEmails.map(signIn));
  const day = new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Europe/Istanbul', year: 'numeric', month: '2-digit', day: '2-digit',
  }).format(new Date());
  const later = new Date(`${day}T00:00:00Z`);
  later.setUTCDate(later.getUTCDate() + 12);
  const date = later.toISOString().slice(0, 10);
  const base = '/rest/v1/reservations';
  const submit = (token, index) => request(base, {
    token,
    method: 'POST',
    prefer: 'return=representation',
    body: {
      equipment_id: 'assembly-bench',
      starts_at: `${date}T${index === 0 ? '09:00' : '09:30'}:00+03:00`,
      ends_at: `${date}T${index === 0 ? '10:00' : '10:30'}:00+03:00`,
    },
  });
  const attempts = await Promise.allSettled(tokens.map(submit));
  try {
    for (const attempt of attempts) {
      if (attempt.status === 'rejected') throw attempt.reason;
    }
    const responses = attempts.map((attempt) => attempt.value);
    assert.equal(responses.filter((response) => response.status === 201).length, 1);
    assert.equal(responses.filter((response) => response.status >= 400 && response.status < 500).length, 1);
    assert.equal(responses.find((response) => !response.ok).body.code, '23P01');
    const winner = responses.find((response) => response.ok).body[0];
    const viewer = tokens[responses.findIndex((response) => !response.ok)];
    const peerRead = await request(`${base}?id=eq.${winner.id}`, { token: viewer });
    assert.equal(peerRead.status, 200);
    assert.deepEqual(peerRead.body, []);

    const busy = await request('/rest/v1/rpc/equipment_busy', {
      token: viewer,
      method: 'POST',
      body: { p_equipment_id: 'assembly-bench', p_day: date },
    });
    assert.equal(busy.status, 200);
    assert.equal(busy.body.length, 1);
    assert.deepEqual(Object.keys(busy.body[0]).sort(), ['ends_at', 'starts_at']);
  } finally {
    for (const [index, attempt] of attempts.entries()) {
      if (attempt.status === 'fulfilled' && attempt.value.ok) {
        const record = attempt.value.body[0];
        const removed = await request(`${base}?id=eq.${record.id}`, {
          token: tokens[index], method: 'DELETE', prefer: 'return=representation',
        });
        assert.deepEqual(removed.body.map((row) => row.id), [record.id]);
      }
    }
  }
});

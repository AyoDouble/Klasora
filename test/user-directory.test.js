const assert = require('node:assert/strict');
const { test } = require('node:test');
const { lookupUserByEmail, normalizeEmail } = require('../user-directory');

test('normalizes email addresses before looking up an existing Klasora profile', async () => {
  const calls = [];
  const expectedUser = { _id: 'existing-id', email: 'student@example.com' };
  const result = await lookupUserByEmail({
    email: '  Student@Example.com ',
    User: {
      async findOne(filter) {
        calls.push(filter);
        return expectedUser;
      }
    },
    supabase: null
  });

  assert.equal(result, expectedUser);
  assert.deepEqual(calls, [{ email: 'student@example.com' }]);
  assert.equal(normalizeEmail(null), '');
});

test('creates a Klasora profile for a confirmed Supabase Auth account missing one', async () => {
  const records = [];
  const lookupPages = [];
  const supabase = {
    auth: {
      admin: {
        async listUsers(options) {
          lookupPages.push(options);
          return {
            data: {
              users: [{
                id: 'auth-user-id',
                email: 'student@example.com',
                email_confirmed_at: '2026-11-28T10:00:00.000Z',
                user_metadata: { full_name: 'Student Example' }
              }]
            },
            error: null
          };
        }
      }
    }
  };
  const User = {
    async findOne() { return null; },
    async create(profile) {
      records.push(profile);
      return { _id: profile.id, ...profile };
    }
  };

  const result = await lookupUserByEmail({
    email: ' Student@Example.com ',
    User,
    supabase,
    resolveAuthUsers: true
  });

  assert.equal(result._id, 'auth-user-id');
  assert.deepEqual(records, [{
    id: 'auth-user-id',
    name: 'Student Example',
    email: 'student@example.com',
    color: '#087e7b'
  }]);
  assert.deepEqual(lookupPages, [{ page: 1, perPage: 1000 }]);
});

test('does not create profiles for unconfirmed or unrelated Auth users', async () => {
  let created = false;
  const result = await lookupUserByEmail({
    email: 'student@example.com',
    User: {
      async findOne() { return null; },
      async create() { created = true; }
    },
    supabase: {
      auth: {
        admin: {
          async listUsers() {
            return {
              data: {
                users: [
                  { id: 'unconfirmed', email: 'student@example.com', email_confirmed_at: null },
                  { id: 'other', email: 'other@example.com', email_confirmed_at: '2026-11-28T10:00:00.000Z' }
                ]
              },
              error: null
            };
          }
        }
      }
    },
    resolveAuthUsers: true
  });

  assert.equal(result, null);
  assert.equal(created, false);
});

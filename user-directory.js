const normalizeEmail = email => typeof email === 'string' ? email.trim().toLowerCase() : '';

const lookupUserByEmail = async ({ email, User, supabase, resolveAuthUsers = false }) => {
  const normalizedEmail = normalizeEmail(email);
  if (!normalizedEmail) return null;

  const existingUser = await User.findOne({ email: normalizedEmail });
  if (existingUser || !resolveAuthUsers || !supabase?.auth?.admin?.listUsers) return existingUser;

  const perPage = 1000;
  for (let page = 1; ; page += 1) {
    const { data, error } = await supabase.auth.admin.listUsers({ page, perPage });
    if (error) throw error;

    const authUser = (data?.users || []).find(user =>
      normalizeEmail(user.email) === normalizedEmail && user.email_confirmed_at
    );
    if (authUser) {
      const metadata = authUser.user_metadata || {};
      const displayName = [metadata.full_name, metadata.name]
        .find(value => typeof value === 'string' && value.trim()) || normalizedEmail.split('@')[0];
      try {
        return await User.create({
          id: authUser.id,
          name: displayName.trim().length >= 2 ? displayName.trim().slice(0, 80) : 'Student',
          email: normalizedEmail,
          color: metadata.color || '#087e7b'
        });
      } catch (createError) {
        const linkedUser = await User.findById(authUser.id) || await User.findOne({ email: normalizedEmail });
        if (linkedUser) return linkedUser;
        throw createError;
      }
    }

    if ((data?.users || []).length < perPage) return null;
  }
};

module.exports = { lookupUserByEmail, normalizeEmail };

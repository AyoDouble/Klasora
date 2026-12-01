const fs = require('node:fs');
const path = require('node:path');

const source = require.resolve('@supabase/supabase-js/dist/umd/supabase.js');
const destination = path.join(__dirname, '..', 'public', 'supabase.js');
fs.copyFileSync(source, destination);

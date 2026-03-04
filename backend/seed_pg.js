const { Client } = require('pg');
const bcrypt = require('bcrypt');

async function seed() {
    const client = new Client({
        user: 'synco_admin',
        host: 'localhost',
        database: 'synco_db',
        password: 'synco_password_123',
        port: 5432,
    });

    await client.connect();

    const hashedPassword = await bcrypt.hash('Massimo2026', 10);
    const id = '123e4567-e89b-12d3-a456-426614174000';
    const email = 'ercument.akin@massimolusso.com';
    const avatarUrl = 'https://images.unsplash.com/photo-1543132220-3ec99c6094dc';
    const videoUrl = 'https://assets.mixkit.co/videos/preview/mixkit-young-man-dancing-hip-hop-on-a-rooftop-34346-large.mp4';

    const query = `
    INSERT INTO "user" (id, email, password, "fullName", role, "danceStyle", level, bio, media, avatar, "videoUrl", "isVerified", "membership_type", "is_partner")
    VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14)
    ON CONFLICT (email) DO UPDATE SET 
      "fullName" = EXCLUDED."fullName",
      avatar = EXCLUDED.avatar,
      "videoUrl" = EXCLUDED."videoUrl",
      "membership_type" = EXCLUDED."membership_type",
      "is_partner" = EXCLUDED."is_partner",
      "isVerified" = EXCLUDED."isVerified";
  `;

    const values = [
        id, email, hashedPassword, 'Ercüment Akın', 'DANCER', 'Hip Hop', 'Pro',
        'Kurucu @ Massimo Lusso. Dans etmek sadece ritim değil, bir yaşam tarzıdır.',
        '', avatarUrl, videoUrl, true, 'Gold', true
    ];

    try {
        await client.query(query, values);
        console.log('Ercüment Akın seeded successfully.');
    } catch (err) {
        console.error('Error seeding user:', err);
    } finally {
        await client.end();
    }
}

seed();

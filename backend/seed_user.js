const { DataSource } = require('typeorm');
const bcrypt = require('bcrypt');
const crypto = require('crypto');

const dataSource = new DataSource({
    type: 'postgres',
    host: 'localhost',
    port: 5432,
    username: 'synco_admin',
    password: 'synco_password_123',
    database: 'synco_db',
    synchronize: false,
});

async function seed() {
    await dataSource.initialize();

    const hashedPassword = await bcrypt.hash('Massimo2026', 10);

    // Custom generated ID
    const id = crypto.randomUUID();

    // Local Backend URLs for the "1st" profile
    const avatarUrl = 'http://192.168.1.37:3000/uploads/ercument_avatar.jpg';
    const videoUrl = 'http://192.168.1.37:3000/uploads/ercument_dance.mp4';

    await dataSource.query(`
    INSERT INTO "user" (id, email, password, "fullName", role, "danceStyle", level, bio, media, avatar, "videoUrl", "isVerified", "membership_type", "is_partner")
    VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14)
    ON CONFLICT (email) DO UPDATE SET 
      "fullName" = EXCLUDED."fullName",
      avatar = EXCLUDED.avatar,
      "videoUrl" = EXCLUDED."videoUrl",
      "isVerified" = EXCLUDED."isVerified",
      "membership_type" = EXCLUDED."membership_type",
      "is_partner" = EXCLUDED."is_partner",
      media = EXCLUDED.media;
  `, [
        id,
        'ercument.akin@massimolusso.com',
        hashedPassword,
        'Ercüment Akın',
        'DANCER',
        'Hip Hop',
        'Pro',
        'Kurucu @ Massimo Lusso. Dans etmek sadece ritim değil, bir yaşam tarzıdır.',
        'http://192.168.1.37:3000/uploads/ercument_avatar.jpg',
        avatarUrl,
        videoUrl,
        true,
        'Gold',
        true
    ]);

    console.log('Ercüment Akın created successfully with Verified badge and media.');
    await dataSource.destroy();
}

seed().catch(err => {
    console.error(err);
    process.exit(1);
});

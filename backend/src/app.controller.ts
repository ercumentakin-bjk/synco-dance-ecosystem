import { Controller, Get, Post, Body, UnauthorizedException } from '@nestjs/common';

@Controller()
export class AppController {
  // Örnek Veritabanımız (Bellekte duruyor)
  private events = [
    {
      id: 1,
      title: 'Dubai Latin Fest',
      date: '20 Kasım, 21:00',
      location: 'Dubai Marina',
      imageUrl: 'event_dubai.jpg',
      category: 'Social Party',
      description: 'Dünyanın en büyük Latin dans festivali Dubai\'de!',
      attendees: [{ name: 'Selin', avatar: 'selin.jpg' }]
    },
    {
      id: 2,
      title: 'Havana Social Club Live',
      date: 'Bu Pazar, 22:00',
      location: 'Havana, Cuba',
      imageUrl: 'event_havana.jpg',
      category: 'Live Music',
      description: 'Küba\'nın efsanevi ritimleriyle dolu bir gece.',
      attendees: [{ name: 'Can', avatar: 'can.jpg' }]
    },
    {
      id: 3,
      title: 'Hip-Hop Battle 2026',
      date: 'Pazar, 18:00',
      location: 'Beşiktaş',
      imageUrl: 'event_hiphop.jpg',
      category: 'Show & Performance',
      description: 'Sahne senin!',
      attendees: [{ name: 'Mert', avatar: 'mert.jpg' }]
    }
  ];

  @Get('events')
  getEvents() {
    return this.events;
  }

  // 🆕 YENİ: ETKİNLİK EKLEME KAPISI
  @Post('events')
  addEvent(@Body() body: any) {
    const newEvent = {
      id: this.events.length + 1,
      title: body.title,
      date: body.date,
      location: body.location,
      imageUrl: body.imageUrl || 'placeholder.jpg', // Resim yoksa varsayılan koy
      category: body.category || 'Genel',
      description: body.description || 'Detaylar yakında...',
      attendees: []
    };
    this.events.push(newEvent); // Listeye ekle
    return { success: true, message: 'Etkinlik oluşturuldu!', event: newEvent };
  }

  @Post('login')
  login(@Body() body: any) {
    if (body.email === 'admin@synco.com' && body.password === '123456') {
      return { success: true, message: 'Hoş geldin Patron!' };
    }
    throw new UnauthorizedException();
  }

  @Post('events/sync')
  syncEvents() {
    // Yapay Zeka Simülasyonu
    const newGlobalEvent = {
      id: this.events.length + 1,
      title: 'Salsa Başlangıç Atölyesi',
      date: 'Cumartesi, 14:00',
      location: 'Kadıköy',
      imageUrl: 'event_salsa.jpg',
      category: 'Workshop',
      description: 'İlk adımı at!',
      attendees: []
    };
    this.events.push(newGlobalEvent);
    return { success: true, count: 1 };
  }
}
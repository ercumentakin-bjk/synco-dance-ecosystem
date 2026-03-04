
import { Injectable } from '@nestjs/common';

@Injectable()
export class EventsService {
    private events = [
        {
            id: 1,
            title: 'Sensual Bachata Night',
            date: 'Perşembe, 21:00',
            location: "Hully's House / Bostancı",
            description: 'Tutkulu dansların adresi.',
            imageUrl: 'event_bachata.jpg',
            category: 'Social Party',
            isPremium: true,
            attendees: [
                { name: 'Selin', avatar: 'selin.jpg' },
                { name: 'Can', avatar: 'can.jpg' },
                { name: 'Elif', avatar: 'elif.jpg' },
            ],
        },
        {
            id: 2,
            title: 'İstanbul Tango Gecesi',
            date: 'Bu Cuma, 21:00',
            location: 'Taksim',
            description: 'Arjantin rüzgarı esiyor.',
            imageUrl: 'event_tango.jpg',
            category: 'Social Party',
            attendees: [
                { name: 'Mert', avatar: 'mert.jpg' },
                { name: 'Ayşe', avatar: 'ayşe.jpg' },
                { name: 'Burak', avatar: 'burak.jpg' },
            ],
        },
        {
            id: 3,
            title: 'Salsa Başlangıç Atölyesi',
            date: 'Cumartesi, 14:00',
            location: 'Kadıköy',
            description: 'İlk adımı at!',
            imageUrl: 'event_salsa.jpg',
            category: 'Workshop',
            attendees: [
                { name: 'Deniz', avatar: 'deniz.jpg' },
                { name: 'Emre', avatar: 'emre.jpg' },
                { name: 'Zeynep', avatar: 'zeynep.jpg' },
            ],
        },
        {
            id: 4,
            title: 'Hip-Hop Battle 2026',
            date: 'Pazar, 18:00',
            location: 'Beşiktaş',
            description: 'Sahne senin!',
            imageUrl: 'event_hiphop.jpg',
            category: 'Show & Performance',
            attendees: [
                { name: 'Kaan', avatar: 'kaan.jpg' },
                { name: 'Pelin', avatar: 'pelin.jpg' },
                { name: 'Ozan', avatar: 'ozan.jpg' },
            ],
        },
    ];

    findAll() {
        return [...this.events].sort((a, b) => {
            if (a.isPremium && !b.isPremium) return -1;
            if (!a.isPremium && b.isPremium) return 1;
            return 0;
        });
    }

    create(event: any) {
        const newEvent = {
            id: Math.floor(Math.random() * 10000), // Basit rastgele ID
            ...event,
            isPremium: event.isPremium || false,
            attendees: event.attendees || [], // Eğer gelmezse boş liste
        };
        this.events.push(newEvent);
        return newEvent;
    }

    findOne(id: string) {
        const eventId = parseInt(id, 10);
        return this.events.find(e => e.id === eventId);
    }

    join(id: string) {
        const eventId = parseInt(id, 10);
        const event = this.events.find(e => e.id === eventId);
        if (!event) throw new Error('Event not found');
        return { message: 'Successfully joined event', eventId };
    }

    syncGlobalEvents() {
        const globalEvents = [
            {
                id: Math.floor(Math.random() * 10000),
                title: "Berlin Salsa Congress 2026",
                location: "Berlin, Germany",
                date: "Oct 10-12",
                description: "World's biggest salsa congress!",
                category: "Festival",
                imageUrl: "event_berlin.jpg",
                isPremium: true,
                attendees: []
            },
            {
                id: Math.floor(Math.random() * 10000),
                title: "Havana Social Club Live",
                location: "Havana, Cuba",
                date: "Next Sunday",
                description: "Authentic Cuban vibes.",
                category: "Live Music",
                imageUrl: "event_havana.jpg",
                attendees: []
            },
            {
                id: Math.floor(Math.random() * 10000),
                title: "Dubai Latin Fest",
                location: "Dubai Marina",
                date: "Nov 20",
                description: "Dance under the stars.",
                category: "Social Party",
                imageUrl: "event_dubai.jpg",
                attendees: []
            }
        ];

        this.events.push(...globalEvents);
        return { message: 'Global events synced!', count: this.events.length };
    }

    getStats() {
        const totalEvents = this.events.length;
        const totalAttendees = this.events.reduce((acc, curr) => acc + (curr.attendees?.length || 0), 0);
        // Mock revenue: 100 USD per attendee for simplicity
        const totalRevenue = totalAttendees * 100;

        const eventStats = this.events.map(event => ({
            id: event.id,
            title: event.title,
            attendees: event.attendees?.length || 0,
            soldTickets: Math.floor((event.attendees?.length || 0) * 1.5) + 5, // Hayali Satılan Bilet
            revenue: (event.attendees?.length || 0) * 100,
            occupancy: Math.floor(Math.random() * 40) + 60, // Mock occupancy 60-100%
        }));

        return {
            summary: {
                totalEvents,
                totalAttendees,
                totalRevenue,
                averageTicketPrice: 100,
            },
            eventStats,
            dailySales: [
                { day: 'Pzt', sales: 120 },
                { day: 'Sal', sales: 150 },
                { day: 'Çar', sales: 180 },
                { day: 'Per', sales: 220 },
                { day: 'Cum', sales: 300 },
                { day: 'Cmt', sales: 450 },
                { day: 'Paz', sales: 380 },
            ]
        };
    }
}


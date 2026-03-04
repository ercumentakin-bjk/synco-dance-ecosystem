import { Controller, Get, Post, Body, Param, NotFoundException } from '@nestjs/common';
import { EventsService } from './events.service';

@Controller('events')
export class EventsController {
    constructor(private readonly eventsService: EventsService) { }

    @Get()
    findAll() {
        return this.eventsService.findAll();
    }

    @Get('stats')
    getStats() {
        return this.eventsService.getStats();
    }

    @Get(':id')
    findOne(@Param('id') id: string) {
        const event = this.eventsService.findOne(id);
        if (!event) throw new NotFoundException('Etkinlik bulunamadı');
        return event;
    }

    @Post()
    create(@Body() event: any) {
        return this.eventsService.create(event);
    }

    @Post(':id/join')
    join(@Param('id') id: string) {
        try {
            return this.eventsService.join(id);
        } catch (e) {
            throw new NotFoundException((e as Error).message);
        }
    }

    @Post('sync')
    sync() {
        return this.eventsService.syncGlobalEvents();
    }
}

import { Controller, Post, Get, Body, Param } from '@nestjs/common';
import { MatchesService } from './matches.service';

@Controller('matches')
export class MatchesController {
    constructor(private readonly matchesService: MatchesService) { }

    @Post()
    async swipeUser(
        @Body() swipeData: { userId: string; targetUserId: string; isLike: boolean }
    ) {
        return this.matchesService.swipe(swipeData.userId, swipeData.targetUserId, swipeData.isLike);
    }

    @Get('my-matches/:userId')
    async getMyMatches(@Param('userId') userId: string) {
        return this.matchesService.getMyMatches(userId);
    }
}

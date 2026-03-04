import { Controller, Post, Param, Get, Query } from '@nestjs/common';
import { RankingService } from './ranking.service';

@Controller('leagues')
export class TierController {
    constructor(private readonly rankingService: RankingService) { }

    @Post('sync/:seasonId')
    async syncGlobalRankings(@Param('seasonId') seasonId: string) {
        await this.rankingService.updateGlobalRankings(seasonId);
        return { message: 'Global rankings and tiers updated successfully.' };
    }

    @Get('tier/:userId')
    async getUserSyncScore(@Param('userId') userId: string) {
        const score = await this.rankingService.calculateSyncScore(userId);
        return { userId, syncScore: score };
    }
}

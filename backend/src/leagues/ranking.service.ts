import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../users/entities/user.entity';
import { Ranking, League, Season } from './entities/league.entity';

@Injectable()
export class RankingService {
    constructor(
        @InjectRepository(User)
        private userRepository: Repository<User>,
        @InjectRepository(Ranking)
        private rankingRepository: Repository<Ranking>,
        @InjectRepository(League)
        private leagueRepository: Repository<League>,
        @InjectRepository(Season)
        private seasonRepository: Repository<Season>,
    ) { }

    /**
     * Calculates the "Sync Score" for a user.
     * Formula: (AI Avg Score * 0.6) + (Battle Win Rate * 40)
     */
    async calculateSyncScore(userId: string): Promise<number> {
        const user = await this.userRepository.findOne({ where: { id: userId } });
        if (!user) return 0;

        const aiAvg = (user.rhythmScore + user.balanceScore + user.flowScore) / 3;

        // Mocking battle stats - in real app these would come from a Battle/Match history service
        const winRate = 0.75; // 75% win rate mock

        const syncScore = (aiAvg * 0.6) + (winRate * 40);
        return Math.round(syncScore * 10) / 10;
    }

    async updateGlobalRankings(seasonId: string) {
        const users = await this.userRepository.find();

        for (const user of users) {
            const score = await this.calculateSyncScore(user.id);

            let ranking = await this.rankingRepository.findOne({
                where: { userId: user.id, seasonId }
            });

            if (!ranking) {
                ranking = this.rankingRepository.create({
                    userId: user.id,
                    seasonId,
                    points: score,
                });
            } else {
                ranking.points = score;
            }

            await this.rankingRepository.save(ranking);
        }

        // Tier Assignment Logic
        await this.assignTiers(seasonId);
    }

    private async assignTiers(seasonId: string) {
        const rankings = await this.rankingRepository.find({
            where: { seasonId },
            order: { points: 'DESC' }
        });

        for (const r of rankings) {
            let tier = 'Bronze';
            if (r.points > 85) tier = 'Elite';
            else if (r.points > 75) tier = 'Gold';
            else if (r.points > 60) tier = 'Silver';

            await this.userRepository.update(r.userId, { tier } as any);
        }
    }
}

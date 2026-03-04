import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Match, MatchStatus } from './entities/match.entity';

@Injectable()
export class MatchesService {
    constructor(
        @InjectRepository(Match)
        private matchRepository: Repository<Match>,
    ) { }

    async swipe(userId: string, targetUserId: string, isLike: boolean): Promise<{ matched: boolean }> {
        // 1. Check if target user has already liked this user
        const existingMatch = await this.matchRepository.findOne({
            where: { userFirstId: targetUserId, userSecondId: userId },
        });

        if (existingMatch) {
            if (isLike && existingMatch.status === MatchStatus.PENDING) {
                // It's a mutual match!
                existingMatch.status = MatchStatus.MATCHED;
                await this.matchRepository.save(existingMatch);
                return { matched: true };
            }
            return { matched: false };
        }

        // 2. If no existing match from the target, create one
        // We only create records if userFirst is liking or explicitly rejecting
        const newMatch = this.matchRepository.create({
            userFirstId: userId,
            userSecondId: targetUserId,
            status: isLike ? MatchStatus.PENDING : MatchStatus.REJECTED,
        });

        // Prevent duplicate swipes in the same direction
        const alreadySwiped = await this.matchRepository.findOne({
            where: { userFirstId: userId, userSecondId: targetUserId }
        });

        if (!alreadySwiped) {
            await this.matchRepository.save(newMatch);
        }

        return { matched: false };
    }

    async getMyMatches(userId: string): Promise<Match[]> {
        return this.matchRepository.find({
            where: [
                { userFirstId: userId, status: MatchStatus.MATCHED },
                { userSecondId: userId, status: MatchStatus.MATCHED },
            ],
            order: {
                createdAt: 'DESC',
            }
        });
    }
}

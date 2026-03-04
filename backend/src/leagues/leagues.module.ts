import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { RankingService } from './ranking.service';
import { TierController } from './tier.controller';
import { League, Season, Ranking } from './entities/league.entity';
import { User } from '../users/entities/user.entity';

@Module({
    imports: [TypeOrmModule.forFeature([League, Season, Ranking, User])],
    providers: [RankingService],
    controllers: [TierController],
    exports: [RankingService],
})
export class LeaguesModule { }

import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { UsersModule } from './users/users.module';
import { AuthModule } from './auth/auth.module';
import { EventsModule } from './events/events.module';
import { MatchesModule } from './matches/matches.module';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { User } from './users/entities/user.entity';
import { UserCollectible } from './users/entities/user-collectible.entity';
import { Partner } from './partners/entities/partner.entity';
import { Wallet } from './partners/entities/wallet.entity';
import { Match } from './matches/entities/match.entity';
import { League, Season, Ranking } from './leagues/entities/league.entity';
import { PartnersModule } from './partners/partners.module';
import { ServeStaticModule } from '@nestjs/serve-static';
import { join } from 'path';
import { LeaguesModule } from './leagues/leagues.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
    }),
    TypeOrmModule.forRootAsync({
      imports: [ConfigModule],
      inject: [ConfigService],
      useFactory: (configService: ConfigService) => ({
        type: 'postgres',
        host: configService.get<string>('DB_HOST'),
        port: configService.get<number>('DB_PORT'),
        username: configService.get<string>('DB_USER'),
        password: configService.get<string>('DB_PASSWORD'),
        database: configService.get<string>('DB_NAME'),
        entities: [User, Partner, Match, UserCollectible, Wallet, League, Season, Ranking],
        synchronize: true, // AUTO-MIGRATION NO PRODUCTION!
      }),
    }),
    ServeStaticModule.forRoot({
      rootPath: join(__dirname, '..', 'uploads'),
      serveRoot: '/uploads',
    }),
    UsersModule,
    PartnersModule,
    AuthModule,
    EventsModule,
    MatchesModule,
    LeaguesModule,
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule { }


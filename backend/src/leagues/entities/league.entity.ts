import { Entity, PrimaryGeneratedColumn, Column, ManyToOne, OneToMany, CreateDateColumn } from 'typeorm';
import { User } from '../../users/entities/user.entity';

@Entity('leagues')
export class League {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    name: string;

    @Column()
    level: string; // e.g., Bronze, Silver, Gold, Platinum, Diamond

    @Column({ nullable: true })
    region: string; // e.g., Global, Europe, North America

    @OneToMany(() => Ranking, (ranking) => ranking.league)
    rankings: Ranking[];
}

@Entity('seasons')
export class Season {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    name: string;

    @Column()
    startDate: Date;

    @Column()
    endDate: Date;

    @Column({ default: true })
    isActive: boolean;

    @OneToMany(() => Ranking, (ranking) => ranking.season)
    rankings: Ranking[];
}

@Entity('rankings')
export class Ranking {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @ManyToOne(() => User)
    user: User;

    @Column()
    userId: string;

    @ManyToOne(() => League, (league) => league.rankings)
    league: League;

    @Column()
    leagueId: string;

    @ManyToOne(() => Season, (season) => season.rankings)
    season: Season;

    @Column()
    seasonId: string;

    @Column({ default: 0 })
    points: number;

    @Column({ nullable: true })
    rank: number;

    @CreateDateColumn()
    updatedAt: Date;
}

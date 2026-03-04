import { Entity, PrimaryGeneratedColumn, Column, CreateDateColumn, Unique } from 'typeorm';

export enum MatchStatus {
    PENDING = 'pending', // userFirst liked userSecond, waiting for userSecond to like back
    MATCHED = 'matched', // mutual like
    REJECTED = 'rejected', // userFirst disliked userSecond
}

@Entity()
@Unique(['userFirstId', 'userSecondId']) // Prevent duplicate match records for same pair in same direction
export class Match {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column()
    userFirstId: string; // The user who initiated the swipe

    @Column()
    userSecondId: string; // The user who was swiped on

    @Column({
        type: 'enum',
        enum: MatchStatus,
        default: MatchStatus.PENDING,
    })
    status: MatchStatus;

    @CreateDateColumn()
    createdAt: Date;
}

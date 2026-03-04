import { Entity, PrimaryGeneratedColumn, Column } from 'typeorm';

export enum UserRole {
  DANCER = 'DANCER',
  INSTRUCTOR = 'INSTRUCTOR',
}

export enum MembershipType {
  FREE = 'Free',
  SILVER = 'Silver',
  GOLD = 'Gold',
}

@Entity()
export class User {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ unique: true })
  email: string;

  @Column()
  password: string;

  @Column()
  fullName: string;

  @Column({
    type: 'enum',
    enum: UserRole,
    default: UserRole.DANCER,
  })
  role: UserRole;

  @Column({ nullable: true })
  danceStyle: string;

  @Column({ nullable: true })
  level: string;

  @Column({ nullable: true })
  bio: string;

  @Column({ nullable: true })
  avatar: string;

  @Column({ nullable: true })
  videoUrl: string;

  @Column({ default: false })
  isVerified: boolean;

  @Column({
    type: 'enum',
    enum: MembershipType,
    default: MembershipType.FREE,
  })
  membership_type: MembershipType;

  @Column({ default: false })
  is_partner: boolean;

  @Column('simple-array', { nullable: true })
  media: string[];

  @Column({ type: 'float', default: 0 })
  aiScore: number;

  @Column({ default: false })
  aiVerified: boolean;

  @Column({ type: 'float', default: 0 })
  rhythmScore: number;

  @Column({ type: 'float', default: 0 })
  balanceScore: number;

  @Column({ type: 'float', default: 0 })
  flowScore: number;

  @Column({ default: 'Bronze' })
  tier: string;

  @Column({ default: false })
  isOnboarded: boolean;
}

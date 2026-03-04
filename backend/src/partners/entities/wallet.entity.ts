import { Entity, PrimaryGeneratedColumn, Column, OneToOne, JoinColumn, UpdateDateColumn } from 'typeorm';
import { Partner } from './partner.entity';

@Entity('wallets')
export class Wallet {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @OneToOne(() => Partner)
    @JoinColumn()
    partner: Partner;

    @Column()
    partnerId: string;

    @Column({ type: 'decimal', precision: 12, scale: 2, default: 0 })
    balance: number;

    @Column({ default: 'USD' })
    currency: string;

    @UpdateDateColumn()
    lastUpdated: Date;
}

import { Entity, PrimaryGeneratedColumn, Column, OneToOne, JoinColumn } from 'typeorm';
import { User } from '../../users/entities/user.entity';

@Entity()
export class Partner {
    @PrimaryGeneratedColumn('uuid')
    id: string;

    @Column({ nullable: true })
    brand_name: string;

    @Column({ default: '#C0C0C0' })
    primary_color: string;

    @Column({ nullable: true })
    custom_logo_url: string;

    @OneToOne(() => User)
    @JoinColumn()
    user: User;

    @Column()
    userId: string;
}

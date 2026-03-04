import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Partner } from './entities/partner.entity';

@Injectable()
export class PartnersService {
    constructor(
        @InjectRepository(Partner)
        private partnersRepository: Repository<Partner>,
    ) { }

    async findByUserId(userId: string): Promise<Partner> {
        let partner = await this.partnersRepository.findOne({ where: { userId } });
        if (!partner) {
            // Create a default partner entry if it doesn't exist
            partner = this.partnersRepository.create({ userId, primary_color: '#C0C0C0' });
            await this.partnersRepository.save(partner);
        }
        return partner;
    }

    async updateSettings(userId: string, data: Partial<Partner>): Promise<Partner> {
        const partner = await this.findByUserId(userId);
        Object.assign(partner, data);
        return this.partnersRepository.save(partner);
    }
}

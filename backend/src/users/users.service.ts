import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, Not } from 'typeorm';
import { User, UserRole } from './entities/user.entity';
import { AnalysisService } from './analysis.service';

@Injectable()
export class UsersService {
    constructor(
        @InjectRepository(User)
        private usersRepository: Repository<User>,
        private analysisService: AnalysisService,
    ) { }

    async getTrendingTalents(): Promise<User[]> {
        return this.usersRepository.find({
            where: { role: UserRole.DANCER, aiVerified: true },
            order: { aiScore: 'DESC' },
            take: 10,
        });
    }

    async analyzeUserVideo(userId: string): Promise<User> {
        const user = await this.usersRepository.findOne({ where: { id: userId } });
        if (!user) {
            throw new NotFoundException('User not found');
        }

        if (!user.videoUrl) {
            throw new Error('User has no video to analyze');
        }

        const analysisResults = await this.analysisService.analyzeVideo(user.videoUrl);

        return this.updateUser(userId, {
            ...analysisResults,
            aiVerified: true,
        });
    }

    async createUser(data: Partial<User>): Promise<User> {
        const user = this.usersRepository.create(data);
        return this.usersRepository.save(user);
    }

    async findByEmail(email: string): Promise<User | null> {
        return this.usersRepository.findOne({ where: { email } });
    }

    async updateUser(id: string, data: Partial<User>): Promise<User> {
        await this.usersRepository.update(id, data);
        return this.usersRepository.findOneOrFail({ where: { id } });
    }

    async discoverUsers(style?: string, level?: string, excludeId?: string): Promise<User[]> {
        const whereClause: any = { role: UserRole.DANCER };

        if (style) whereClause.danceStyle = style;
        if (level) whereClause.level = level;
        if (excludeId) whereClause.id = Not(excludeId);

        return this.usersRepository.find({
            where: whereClause,
            take: 20 // Sınırlı sayıda keşif önerisi
        });
    }
}

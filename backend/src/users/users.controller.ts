import { Controller, Get, Patch, Param, Body, Query } from '@nestjs/common';
import { UsersService } from './users.service';

@Controller('users')
export class UsersController {
    constructor(private readonly usersService: UsersService) { }

    @Patch(':id/profile')
    async updateProfile(
        @Param('id') id: string,
        @Body() profileData: { danceStyle?: string; level?: string; bio?: string; media?: string[] }
    ) {
        return this.usersService.updateUser(id, profileData);
    }

    @Get('discover')
    async discoverUsers(
        @Query('style') style?: string,
        @Query('level') level?: string,
        @Query('exclude') excludeId?: string
    ) {
        return this.usersService.discoverUsers(style, level, excludeId);
    }

    @Get('trending')
    async getTrending() {
        return this.usersService.getTrendingTalents();
    }

    @Patch(':id/analyze')
    async analyzeVideo(@Param('id') id: string) {
        return this.usersService.analyzeUserVideo(id);
    }

    @Patch(':id/onboard')
    async completeOnboarding(@Param('id') id: string) {
        return this.usersService.updateUser(id, { isOnboarded: true });
    }
}

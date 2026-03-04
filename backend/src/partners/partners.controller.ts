import { Controller, Get, Patch, Post, Body, Param, UseInterceptors, UploadedFile, BadRequestException } from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { diskStorage } from 'multer';
import { extname } from 'path';
import { PartnersService } from './partners.service';

@Controller('partners')
export class PartnersController {
    constructor(private readonly partnersService: PartnersService) { }

    @Get('settings/:userId')
    getSettings(@Param('userId') userId: string) {
        return this.partnersService.findByUserId(userId);
    }

    @Patch('settings/:userId')
    updateSettings(@Param('userId') userId: string, @Body() data: any) {
        return this.partnersService.updateSettings(userId, data);
    }

    @Post('logo/:userId')
    @UseInterceptors(FileInterceptor('file', {
        storage: diskStorage({
            destination: './uploads',
            filename: (req, file, cb) => {
                const randomName = Array(32).fill(null).map(() => (Math.round(Math.random() * 16)).toString(16)).join('');
                cb(null, `${randomName}${extname(file.originalname)}`);
            },
        }),
        fileFilter: (req, file, cb) => {
            if (!file.originalname.match(/\.(jpg|jpeg|png|svg)$/)) {
                return cb(new BadRequestException('Only image files are allowed!'), false);
            }
            cb(null, true);
        },
    }))
    async uploadLogo(@Param('userId') userId: string, @UploadedFile() file: Express.Multer.File) {
        if (!file) {
            throw new BadRequestException('File is required');
        }
        const custom_logo_url = file.filename;
        return this.partnersService.updateSettings(userId, { custom_logo_url });
    }
}

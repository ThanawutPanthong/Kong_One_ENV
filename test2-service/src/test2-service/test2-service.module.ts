import { Module } from '@nestjs/common';
import { Test2ServiceController } from './test2-service.controller';
import { Test2ServiceService } from './test2-service.service';

@Module({
  controllers: [Test2ServiceController],
  providers: [Test2ServiceService],
})
export class Test2ServiceModule {}

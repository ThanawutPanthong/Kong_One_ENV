import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { Test2ServiceModule } from './test2-service/test2-service.module';
import { AuthModule } from './auth/auth.module';

@Module({
  imports: [Test2ServiceModule, AuthModule],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}

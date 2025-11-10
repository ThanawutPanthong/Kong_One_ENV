import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { TestServiceModule } from './test-service/test-service.module';
import { AuthModule } from './auth/auth.module';

@Module({
  imports: [TestServiceModule, AuthModule],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}

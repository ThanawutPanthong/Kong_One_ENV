import { Controller, Get } from '@nestjs/common';

@Controller('test-service')
export class TestServiceController {
  constructor() {}

  @Get()
  testService(): string {
    console.log('Test service endpoint hit');
    return 'This is a test service';
  }
}

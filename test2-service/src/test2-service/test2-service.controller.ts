import { Controller, Get } from '@nestjs/common';

@Controller('test2-service')
export class Test2ServiceController {
  constructor() {}

  @Get()
  test2Service(): string {
    console.log('Test 2 service endpoint hit');
    return 'This is a test 2 service';
  }
}

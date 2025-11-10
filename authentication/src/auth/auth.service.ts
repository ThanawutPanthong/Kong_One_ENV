import { Injectable, UnauthorizedException } from '@nestjs/common';
import { UsersService } from '../users/users.service';
import { JwtService } from '@nestjs/jwt';
import { jwtConstants } from './constants';
import { ConfigService } from '../config/config.service';
import { Request } from 'express';

interface DecodedToken {
  username: string;
  sub: number;
}

interface LoginData {
  username: string;
  password: string;
}

@Injectable()
export class AuthService {
  constructor(
    private usersService: UsersService,
    private jwtService: JwtService,
    private configService: ConfigService,
  ) {}

  async signIn(
    username: string,
    pass: string,
  ): Promise<{ access_token: string }> {
    const user = await this.usersService.findOne(username);
    if (!user || user.password !== pass) {
      throw new UnauthorizedException('Invalid credentials');
    }
    const payload = { sub: user.id, username: user.username };
    return {
      access_token: await this.jwtService.signAsync(payload),
    };
  }

  async validateUser(req: Request, body: LoginData) {
    // Get original request information from Kong headers
    const originalPath = (req.headers['x-original-path'] as string) || req.path;
    const originalMethod =
      (req.headers['x-original-method'] as string) || req.method;
    const serviceName = req.headers['x-service-name'] as string;
    const originalUri = req.headers['x-original-uri'] as string;

    console.log(
      `Validating request: ${originalMethod} ${originalPath} for service: ${serviceName}`,
    );
    console.log('Request body received:', body);

    // Check if path should bypass authentication
    if (this.configService.isPathBypassed(originalPath, originalMethod)) {
      console.log(
        `Path ${originalMethod} ${originalPath} is bypassed, processing internally`,
      );

      return { id: '', username: '' };

      // Handle internal routing for bypassed paths
      // return this.handleBypassedPath(originalPath, originalMethod, req, body);
    }

    // Regular authentication required
    const tokenExist = req.headers?.authorization;
    if (!tokenExist) {
      throw new UnauthorizedException('No token provided');
    }

    try {
      const decodedToken: DecodedToken =
        await this.jwtService.verifyAsync<DecodedToken>(
          tokenExist.split(' ')[1],
          {
            secret: jwtConstants.secret,
          },
        );

      const checkUserExist = await this.usersService.findById(decodedToken.sub);
      if (checkUserExist) {
        // Log access information
        console.log(`User ${checkUserExist.username} accessing:`, {
          originalPath,
          originalMethod,
          serviceName,
          originalUri,
          timestamp: new Date().toISOString(),
        });

        return {
          id: checkUserExist.id,
          username: checkUserExist.username,
          email: checkUserExist.email,
          accessInfo: {
            originalPath,
            originalMethod,
            serviceName,
            originalUri,
          },
        };
      } else {
        throw new UnauthorizedException('User not found');
      }
    } catch (error) {
      const errorMessage =
        error && typeof error === 'object' && 'message' in error
          ? (error as { message?: string }).message
          : String(error);
      console.error('Token validation error:', errorMessage);
      throw new UnauthorizedException('Invalid token');
    }
  }

  private async handleBypassedPath(
    path: string,
    method: string,
    req: Request,
    body: LoginData,
  ) {
    // Handle login path internally
    if (path === '/authen-service/auth/login' && method === 'POST') {
      // ใช้ body ที่ส่งมาจาก Kong
      const loginData = body || req.body;
      console.log('Login data received:', loginData);

      if (!loginData || !loginData.username || !loginData.password) {
        throw new UnauthorizedException('Username and password required');
      }

      const result = await this.signIn(loginData.username, loginData.password);
      return {
        ...result,
        message: 'Login successful',
        bypassedPath: true,
      };
    }

    // Handle health check
    if (path === '/authen-service/auth/health' && method === 'GET') {
      return {
        status: 'healthy',
        timestamp: new Date().toISOString(),
        bypassedPath: true,
      };
    }

    // Default response for unknown bypassed paths
    return {
      message: 'Path bypassed successfully',
      path: path,
      method: method,
      bypassedPath: true,
    };
  }

  getUser() {
    return 'get user detail';
  }
}

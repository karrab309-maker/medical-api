import { Injectable, signal, computed } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Router } from '@angular/router';
import { Observable, tap, catchError, of, map } from 'rxjs';
import { apiConfig } from '../config/api.config';
import { User } from '../models/user.model';

export interface LoginRequest {
  username: string;
  password: string;
}

export interface RegisterRequest {
  name: string;
  username: string;
  email: string;
  password: string;
  password_confirmation: string;
  role: 'Admin' | 'Doctor' | 'Patient';
}

export interface AuthResponse {
  success: boolean;
  message?: string;
  user?: User;
  token?: string;
  errors?: Record<string, string[]>;
}

@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly tokenKey = 'medical_token';
  private readonly userKey = 'medical_user';

  private currentUser = signal<User | null>(null);
  private token = signal<string | null>(null);

  user = this.currentUser.asReadonly();
  isAuthenticated = computed(() => !!this.token());

  constructor(
    private http: HttpClient,
    private router: Router
  ) {
    const stored = localStorage.getItem(this.tokenKey);
    const userJson = localStorage.getItem(this.userKey);
    if (stored) this.token.set(stored);
    if (userJson) {
      try {
        this.currentUser.set(JSON.parse(userJson) as User);
      } catch {}
    }
  }

  login(body: LoginRequest): Observable<AuthResponse> {
    return this.http
      .post<AuthResponse>(`${apiConfig.baseUrl}/auth/login`, body)
      .pipe(
        tap((res) => {
          if (res.success && res.token && res.user) {
            this.token.set(res.token);
            this.currentUser.set(res.user);
            localStorage.setItem(this.tokenKey, res.token);
            localStorage.setItem(this.userKey, JSON.stringify(res.user));
          }
        })
      );
  }

  register(body: RegisterRequest): Observable<AuthResponse> {
    return this.http.post<AuthResponse>(`${apiConfig.baseUrl}/auth/register`, body).pipe(
      tap((res) => {
        if (res.success && res.token && res.user) {
          this.token.set(res.token!);
          this.currentUser.set(res.user!);
          localStorage.setItem(this.tokenKey, res.token!);
          localStorage.setItem(this.userKey, JSON.stringify(res.user));
        }
      })
    );
  }

  logout(): Observable<AuthResponse> {
    const t = this.token();
    this.token.set(null);
    this.currentUser.set(null);
    localStorage.removeItem(this.tokenKey);
    localStorage.removeItem(this.userKey);
    if (t) {
      return this.http
        .post<AuthResponse>(`${apiConfig.baseUrl}/auth/logout`, {}, {
          headers: { Authorization: `Bearer ${t}` },
        })
        .pipe(catchError(() => of({ success: true })));
    }
    return of({ success: true });
  }

  getToken(): string | null {
    return this.token();
  }

  refreshUser(): Observable<User> {
    return this.http.get<{ success: boolean; user: User }>(`${apiConfig.baseUrl}/auth/me`).pipe(
      tap((res) => {
        if (res.success && res.user) {
          this.currentUser.set(res.user);
          localStorage.setItem(this.userKey, JSON.stringify(res.user));
        }
      }),
      map((res) => {
        if (!res.success || !res.user) throw new Error('Not authenticated');
        return res.user;
      })
    );
  }

  hasRole(role: string): boolean {
    return this.currentUser()?.role === role;
  }

  isAdmin(): boolean {
    return this.hasRole('Admin');
  }

  isDoctor(): boolean {
    return this.hasRole('Doctor');
  }

  isPatient(): boolean {
    return this.hasRole('Patient');
  }
}

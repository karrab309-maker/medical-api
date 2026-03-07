import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { apiConfig } from '../config/api.config';
import {
  Patient,
  Operation,
  HealthIndicator,
  Alert,
  Message,
  Report,
} from '../models/patient.model';

export interface ApiListResponse<T> {
  success: boolean;
  data: T[];
  message?: string;
}

export interface ApiSingleResponse<T> {
  success: boolean;
  data: T;
  message?: string;
}

@Injectable({ providedIn: 'root' })
export class ApiService {
  constructor(private http: HttpClient) {}

  // Dashboard (médecin / admin)
  getDashboardStats(): Observable<{ success: boolean; data: { patients: number; doctors: number; appointments: number; alerts: number } }> {
    return this.http.get<{ success: boolean; data: { patients: number; doctors: number; appointments: number; alerts: number } }>(
      `${apiConfig.baseUrl}/dashboard/stats`
    );
  }

  getDashboardChartData(days = 30): Observable<{ success: boolean; data: { labels: string[]; consultations: number[] } }> {
    return this.http.get<{ success: boolean; data: { labels: string[]; consultations: number[] } }>(
      `${apiConfig.baseUrl}/dashboard/chart-data`,
      { params: { days: String(days) } }
    );
  }

  getRecentAppointments(limit = 10): Observable<ApiListResponse<Operation>> {
    return this.http.get<ApiListResponse<Operation>>(
      `${apiConfig.baseUrl}/dashboard/recent-appointments`,
      { params: { limit: String(limit) } }
    );
  }

  getDoctors(): Observable<ApiListResponse<import('../models/user.model').User>> {
    return this.http.get<ApiListResponse<import('../models/user.model').User>>(
      `${apiConfig.baseUrl}/doctors`
    );
  }

  // Patients
  getPatients(): Observable<ApiListResponse<Patient>> {
    return this.http.get<ApiListResponse<Patient>>(`${apiConfig.baseUrl}/patients`);
  }

  getPatient(id: number): Observable<ApiSingleResponse<Patient>> {
    return this.http.get<ApiSingleResponse<Patient>>(`${apiConfig.baseUrl}/patients/${id}`);
  }

  createPatient(body: Partial<Patient>): Observable<ApiSingleResponse<Patient>> {
    return this.http.post<ApiSingleResponse<Patient>>(`${apiConfig.baseUrl}/patients`, body);
  }

  updatePatient(id: number, body: Partial<Patient>): Observable<ApiSingleResponse<Patient>> {
    return this.http.put<ApiSingleResponse<Patient>>(`${apiConfig.baseUrl}/patients/${id}`, body);
  }

  deletePatient(id: number): Observable<{ success: boolean; message?: string }> {
    return this.http.delete<{ success: boolean; message?: string }>(
      `${apiConfig.baseUrl}/patients/${id}`
    );
  }

  // Operations
  getOperations(patientId?: number): Observable<ApiListResponse<Operation>> {
    let params = new HttpParams();
    if (patientId) params = params.set('patient_id', patientId);
    return this.http.get<ApiListResponse<Operation>>(`${apiConfig.baseUrl}/operations`, {
      params: params.keys().length ? params : undefined,
    });
  }

  getOperation(id: number): Observable<ApiSingleResponse<Operation>> {
    return this.http.get<ApiSingleResponse<Operation>>(
      `${apiConfig.baseUrl}/operations/${id}`
    );
  }

  createOperation(body: Partial<Operation>): Observable<ApiSingleResponse<Operation>> {
    return this.http.post<ApiSingleResponse<Operation>>(
      `${apiConfig.baseUrl}/operations`,
      body
    );
  }

  updateOperation(
    id: number,
    body: Partial<Operation>
  ): Observable<ApiSingleResponse<Operation>> {
    return this.http.put<ApiSingleResponse<Operation>>(
      `${apiConfig.baseUrl}/operations/${id}`,
      body
    );
  }

  deleteOperation(id: number): Observable<{ success: boolean }> {
    return this.http.delete<{ success: boolean }>(`${apiConfig.baseUrl}/operations/${id}`);
  }

  // Health indicators
  getHealthIndicators(patientId?: number): Observable<ApiListResponse<HealthIndicator>> {
    let params = new HttpParams();
    if (patientId) params = params.set('patient_id', patientId);
    return this.http.get<ApiListResponse<HealthIndicator>>(
      `${apiConfig.baseUrl}/health-indicators`,
      { params: params.keys().length ? params : undefined }
    );
  }

  createHealthIndicator(
    body: Partial<HealthIndicator>
  ): Observable<ApiSingleResponse<HealthIndicator>> {
    return this.http.post<ApiSingleResponse<HealthIndicator>>(
      `${apiConfig.baseUrl}/health-indicators`,
      body
    );
  }

  updateHealthIndicator(
    id: number,
    body: Partial<HealthIndicator>
  ): Observable<ApiSingleResponse<HealthIndicator>> {
    return this.http.put<ApiSingleResponse<HealthIndicator>>(
      `${apiConfig.baseUrl}/health-indicators/${id}`,
      body
    );
  }

  deleteHealthIndicator(id: number): Observable<{ success: boolean }> {
    return this.http.delete<{ success: boolean }>(
      `${apiConfig.baseUrl}/health-indicators/${id}`
    );
  }

  // Alerts
  getAlerts(patientId?: number, status?: string): Observable<ApiListResponse<Alert>> {
    let params = new HttpParams();
    if (patientId) params = params.set('patient_id', patientId);
    if (status) params = params.set('status', status);
    return this.http.get<ApiListResponse<Alert>>(`${apiConfig.baseUrl}/alerts`, {
      params: params.keys().length ? params : undefined,
    });
  }

  acknowledgeAlert(id: number): Observable<ApiSingleResponse<Alert>> {
    return this.http.patch<ApiSingleResponse<Alert>>(
      `${apiConfig.baseUrl}/alerts/${id}/acknowledge`,
      {}
    );
  }

  // Messages (sync Dashboard / app mobile)
  getMessages(withUserId?: number): Observable<ApiListResponse<Message>> {
    let params = new HttpParams();
    if (withUserId) params = params.set('with_user_id', String(withUserId));
    return this.http.get<ApiListResponse<Message>>(`${apiConfig.baseUrl}/messages`, {
      params: params.keys().length ? params : undefined,
    });
  }

  getMessage(id: number): Observable<ApiSingleResponse<Message>> {
    return this.http.get<ApiSingleResponse<Message>>(
      `${apiConfig.baseUrl}/messages/${id}`
    );
  }

  sendMessage(receiver_id: number, content: string, attachment?: File): Observable<ApiSingleResponse<Message>> {
    if (attachment) {
      const form = new FormData();
      form.append('receiver_id', String(receiver_id));
      if (content) form.append('content', content);
      form.append('attachment', attachment);
      return this.http.post<ApiSingleResponse<Message>>(`${apiConfig.baseUrl}/messages`, form);
    }
    return this.http.post<ApiSingleResponse<Message>>(`${apiConfig.baseUrl}/messages`, {
      receiver_id,
      content: content || '[Fichier joint]',
    });
  }

  markMessageRead(id: number): Observable<ApiSingleResponse<Message>> {
    return this.http.patch<ApiSingleResponse<Message>>(
      `${apiConfig.baseUrl}/messages/${id}/read`,
      {}
    );
  }

  // Reports
  getReports(patientId?: number): Observable<ApiListResponse<Report>> {
    let params = new HttpParams();
    if (patientId) params = params.set('patient_id', patientId);
    return this.http.get<ApiListResponse<Report>>(`${apiConfig.baseUrl}/reports`, {
      params: params.keys().length ? params : undefined,
    });
  }

  getReport(id: number): Observable<ApiSingleResponse<Report>> {
    return this.http.get<ApiSingleResponse<Report>>(`${apiConfig.baseUrl}/reports/${id}`);
  }

  createReport(patient_id: number, report_type: string, content?: string): Observable<ApiSingleResponse<Report>> {
    return this.http.post<ApiSingleResponse<Report>>(`${apiConfig.baseUrl}/reports`, {
      patient_id,
      report_type,
      content: content ?? undefined,
    });
  }

  uploadProfilePhoto(file: File): Observable<{ success: boolean; user: import('../models/user.model').User; profile_photo_url?: string }> {
    const form = new FormData();
    form.append('photo', file);
    return this.http.post<{ success: boolean; user: import('../models/user.model').User; profile_photo_url?: string }>(
      `${apiConfig.baseUrl}/auth/profile-photo`,
      form
    );
  }

  uploadDressingPhoto(patientId: number, file: File, pain_level?: number, temperature?: number, dressing_status?: string): Observable<ApiSingleResponse<HealthIndicator> & { image_url?: string }> {
    const form = new FormData();
    form.append('image', file);
    if (pain_level != null) form.append('pain_level', String(pain_level));
    if (temperature != null) form.append('temperature', String(temperature));
    if (dressing_status) form.append('dressing_status', dressing_status);
    return this.http.post<ApiSingleResponse<HealthIndicator> & { image_url?: string }>(
      `${apiConfig.baseUrl}/patients/${patientId}/dressing-photo`,
      form
    );
  }
}

import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink } from '@angular/router';
import { ApiService } from '../../core/services/api.service';
import { AuthService } from '../../core/services/auth.service';
import { Operation } from '../../core/models/patient.model';

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [CommonModule, RouterLink],
  templateUrl: './dashboard.component.html',
  styleUrl: './dashboard.component.scss',
})
export class DashboardComponent implements OnInit {
  private api = inject(ApiService);
  auth = inject(AuthService);

  stats = {
    patients: 0,
    doctors: 0,
    appointments: 0,
    alerts: 0,
  };
  chartLabels: string[] = [];
  chartValues: number[] = [];
  recentAppointments: Operation[] = [];
  loading = true;
  chartLoading = true;

  ngOnInit(): void {
    this.loadStats();
    this.loadChart();
    this.loadRecentAppointments();
  }

  loadStats(): void {
    this.loading = true;
    this.api.getDashboardStats().subscribe({
      next: (r) => {
        if (r.success && r.data) {
          this.stats = { ...r.data };
        }
        this.loading = false;
      },
      error: () => (this.loading = false),
    });
  }

  loadChart(): void {
    this.chartLoading = true;
    this.api.getDashboardChartData(30).subscribe({
      next: (r) => {
        if (r.success && r.data) {
          this.chartLabels = r.data.labels ?? [];
          this.chartValues = r.data.consultations ?? [];
        }
        this.chartLoading = false;
      },
      error: () => (this.chartLoading = false),
    });
  }

  loadRecentAppointments(): void {
    this.api.getRecentAppointments(10).subscribe({
      next: (r) => {
        this.recentAppointments = (r.data ?? []).slice(0, 10);
      },
      error: () => {},
    });
  }

  getChartMax(): number {
    const m = Math.max(...this.chartValues, 1);
    return m;
  }

  deleteOperation(id: number): void {
    if (!confirm('Supprimer ce rendez-vous ?')) return;
    this.api.deleteOperation(id).subscribe({
      next: () => this.loadRecentAppointments(),
      error: () => {},
    });
  }

  patientName(op: Operation): string {
    const p = op.patient;
    if (!p) return `Patient #${op.patient_id}`;
    const fn = (p as unknown as { first_name?: string }).first_name;
    const ln = (p as unknown as { last_name?: string }).last_name;
    if (fn || ln) return [fn, ln].filter(Boolean).join(' ');
    return (p as unknown as { user?: { name?: string } }).user?.name ?? `Patient #${op.patient_id}`;
  }

  doctorName(op: Operation): string {
    const d = op.doctor;
    return (d as unknown as { name?: string })?.name ?? `Médecin #${op.doctor_id}`;
  }
}

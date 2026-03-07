import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink, ActivatedRoute } from '@angular/router';
import { ApiService } from '../../../core/services/api.service';
import { AuthService } from '../../../core/services/auth.service';
import { Patient } from '../../../core/models/patient.model';

@Component({
  selector: 'app-patient-list',
  standalone: true,
  imports: [CommonModule, RouterLink],
  templateUrl: './patient-list.component.html',
  styleUrl: './patient-list.component.scss',
})
export class PatientListComponent implements OnInit {
  patients: Patient[] = [];
  loading = true;
  error = '';
  searchQuery = '';

  constructor(
    private api: ApiService,
    public auth: AuthService,
    private route: ActivatedRoute
  ) {}

  ngOnInit(): void {
    this.route.queryParams.subscribe((qp) => {
      this.searchQuery = (qp['search'] ?? '').trim().toLowerCase();
    });
    this.load();
  }

  get filteredPatients(): Patient[] {
    if (!this.searchQuery) return this.patients;
    const q = this.searchQuery;
    return this.patients.filter((p) => {
      const name = [p.first_name, p.last_name].filter(Boolean).join(' ').toLowerCase() || (p.user?.name ?? '').toLowerCase();
      const email = (p.user?.email ?? '').toLowerCase();
      return name.includes(q) || email.includes(q);
    });
  }

  load(): void {
    this.loading = true;
    this.error = '';
    this.api.getPatients().subscribe({
      next: (r) => {
        this.patients = r.data ?? [];
        this.loading = false;
      },
      error: (err) => {
        this.error = err.error?.message ?? 'Erreur lors du chargement';
        this.loading = false;
      },
    });
  }

  canAdd(): boolean {
    const u = this.auth.user();
    return u?.role === 'Admin' || u?.role === 'Doctor';
  }

  canDelete(): boolean {
    return this.auth.isAdmin();
  }

  deletePatient(id: number, event: Event): void {
    event.preventDefault();
    event.stopPropagation();
    if (!confirm('Supprimer ce patient ?')) return;
    this.api.deletePatient(id).subscribe({
      next: () => this.load(),
      error: (err) => (this.error = err.error?.message ?? 'Erreur'),
    });
  }
}

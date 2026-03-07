import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { ApiService } from '../../../core/services/api.service';
import { AuthService } from '../../../core/services/auth.service';
import { Patient } from '../../../core/models/patient.model';
import { apiConfig } from '../../../core/config/api.config';

@Component({
  selector: 'app-patient-detail',
  standalone: true,
  imports: [CommonModule, RouterLink],
  templateUrl: './patient-detail.component.html',
  styleUrl: './patient-detail.component.scss',
})
export class PatientDetailComponent implements OnInit {
  patient: Patient | null = null;
  loading = true;
  error = '';
  apiConfig = apiConfig;

  constructor(
    private route: ActivatedRoute,
    private api: ApiService,
    public auth: AuthService
  ) {}

  ngOnInit(): void {
    const id = this.route.snapshot.paramMap.get('id');
    if (id) {
      this.api.getPatient(+id).subscribe({
        next: (r) => {
          this.patient = r.data;
          this.loading = false;
        },
        error: (err) => {
          this.error = err.error?.message ?? 'Patient non trouvé';
          this.loading = false;
        },
      });
    } else {
      this.loading = false;
    }
  }

  canEdit(): boolean {
    return this.auth.isAdmin() || this.auth.isDoctor();
  }

  getHealthIndicators() {
    return this.patient?.health_indicators ?? this.patient?.healthIndicators ?? [];
  }
}

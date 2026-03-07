import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { ApiService } from '../../../core/services/api.service';
import { AuthService } from '../../../core/services/auth.service';
import { Patient, Operation } from '../../../core/models/patient.model';

@Component({
  selector: 'app-patient-form',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule, RouterLink],
  templateUrl: './patient-form.component.html',
  styleUrl: './patient-form.component.scss',
})
export class PatientFormComponent implements OnInit {
  private fb = inject(FormBuilder);
  private route = inject(ActivatedRoute);
  private router = inject(Router);
  private api = inject(ApiService);
  auth = inject(AuthService);

  isEdit = false;
  id: number | null = null;
  /** Première opération du patient (pour édition) */
  firstOperation: Operation | null = null;

  form = this.fb.nonNullable.group({
    user_id: [0, [Validators.required, Validators.min(1)]],
    first_name: [''],
    last_name: [''],
    age: [0, [Validators.required, Validators.min(0), Validators.max(150)]],
    gender: ['Male', Validators.required],
    phone: [''],
    address: [''],
    medical_history: [''],
    diagnosis: [''],
    current_illness: [''],
    prescribed_treatment: [''],
    doctor_observations: [''],
    pre_op_report: [''],
    post_op_report: [''],
  });

  /** Formulaire opération (type + date) — optionnel, pour la première opération */
  operationForm = this.fb.nonNullable.group({
    operation_type: [''],
    operation_date: [''],
    operation_notes: [''],
  });

  error = '';
  loading = false;
  users: { id: number; name: string; username: string }[] = [];

  ngOnInit(): void {
    const idParam = this.route.snapshot.paramMap.get('id');
    if (idParam && idParam !== 'new') {
      this.isEdit = true;
      this.id = +idParam;
      this.api.getPatient(this.id).subscribe({
        next: (r) => {
          const p = r.data;
          this.form.patchValue({
            user_id: p.user_id,
            first_name: p.first_name ?? '',
            last_name: p.last_name ?? '',
            age: p.age,
            gender: p.gender,
            phone: p.phone ?? '',
            address: p.address ?? '',
            medical_history: p.medical_history ?? '',
            diagnosis: p.diagnosis ?? '',
            current_illness: p.current_illness ?? '',
            prescribed_treatment: p.prescribed_treatment ?? '',
            doctor_observations: p.doctor_observations ?? '',
            pre_op_report: p.pre_op_report ?? '',
            post_op_report: p.post_op_report ?? '',
          });
          const ops = p.operations ?? [];
          this.firstOperation = ops.length > 0 ? ops[0] : null;
          if (this.firstOperation) {
            const d = this.firstOperation.operation_date;
            const dateStr = d ? (d.includes('T') ? d.slice(0, 10) : d.slice(0, 10)) : '';
            this.operationForm.patchValue({
              operation_type: this.firstOperation.operation_type ?? '',
              operation_date: dateStr,
              operation_notes: this.firstOperation.notes ?? '',
            });
          }
        },
        error: () => (this.error = 'Patient non trouvé'),
      });
    }
    if (!this.isEdit) {
      this.auth.refreshUser().subscribe();
    }
  }

  getPatientPayload(): Partial<Patient> {
    const f = this.form.getRawValue();
    return {
      user_id: f.user_id,
      first_name: f.first_name || undefined,
      last_name: f.last_name || undefined,
      age: f.age,
      gender: f.gender,
      phone: f.phone || undefined,
      address: f.address || undefined,
      medical_history: f.medical_history || undefined,
      diagnosis: f.diagnosis || undefined,
      current_illness: f.current_illness || undefined,
      prescribed_treatment: f.prescribed_treatment || undefined,
      doctor_observations: f.doctor_observations || undefined,
      pre_op_report: f.pre_op_report || undefined,
      post_op_report: f.post_op_report || undefined,
    };
  }

  submit(): void {
    if (this.form.invalid || this.loading) return;
    this.error = '';
    this.loading = true;
    const body = this.getPatientPayload();
    const op = this.operationForm.getRawValue();
    const hasOperation = !!(op.operation_type?.trim() && op.operation_date);

    if (this.isEdit && this.id) {
      this.api.updatePatient(this.id, body).subscribe({
        next: () => {
          if (hasOperation && this.id) {
            this.upsertOperation(this.id, op);
          } else {
            this.router.navigate(['/patients', this.id]);
          }
        },
        error: (err) => {
          this.error = err.error?.message ?? 'Erreur';
          this.loading = false;
        },
      });
    } else {
      this.api.createPatient(body).subscribe({
        next: (r) => {
          const patientId = r.data.id;
          if (hasOperation && patientId) {
            this.upsertOperation(patientId, op);
          } else {
            this.router.navigate(['/patients', patientId]);
          }
        },
        error: (err) => {
          this.error = err.error?.message ?? (err.error?.errors ? JSON.stringify(err.error.errors) : 'Erreur');
          this.loading = false;
        },
      });
    }
  }

  private upsertOperation(patientId: number, op: { operation_type: string; operation_date: string; operation_notes: string }): void {
    const createPayload = {
      patient_id: patientId,
      operation_type: op.operation_type.trim(),
      operation_date: op.operation_date,
      notes: op.operation_notes || undefined,
    };
    const updatePayload = {
      operation_type: op.operation_type.trim(),
      operation_date: op.operation_date,
      notes: op.operation_notes || undefined,
    };
    if (this.firstOperation?.id) {
      this.api.updateOperation(this.firstOperation.id, updatePayload).subscribe({
        next: () => this.router.navigate(['/patients', patientId]),
        error: (err) => {
          this.error = err.error?.message ?? 'Erreur opération';
          this.loading = false;
        },
      });
    } else {
      this.api.createOperation(createPayload).subscribe({
        next: () => this.router.navigate(['/patients', patientId]),
        error: (err) => {
          this.error = err.error?.message ?? 'Erreur opération';
          this.loading = false;
        },
      });
    }
  }
}

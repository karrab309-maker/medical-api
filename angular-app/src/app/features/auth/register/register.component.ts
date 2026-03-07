import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';

@Component({
  selector: 'app-register',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule, RouterLink],
  templateUrl: './register.component.html',
  styleUrl: './register.component.scss',
})
export class RegisterComponent {
  private fb = inject(FormBuilder);
  private auth = inject(AuthService);
  private router = inject(Router);

  form = this.fb.nonNullable.group(
    {
      name: ['', [Validators.required, Validators.minLength(2)]],
      username: ['', [Validators.required, Validators.minLength(2)]],
      email: ['', [Validators.required, Validators.email]],
      password: ['', [Validators.required, Validators.minLength(6)]],
      password_confirmation: ['', Validators.required],
      role: ['Patient' as const, Validators.required],
    },
    {
      validators: (g) =>
        g.get('password')?.value === g.get('password_confirmation')?.value
          ? null
          : { mismatch: true },
    }
  );
  error = '';
  loading = false;
  roles = [
    { value: 'Admin', label: 'Administrateur' },
    { value: 'Doctor', label: 'Médecin' },
    { value: 'Patient', label: 'Patient' },
  ] as const;

  submit(): void {
    if (this.form.invalid || this.loading) return;
    this.error = '';
    this.loading = true;
    this.auth.register(this.form.getRawValue()).subscribe({
      next: (res) => {
        if (res.success) this.router.navigate(['/dashboard']);
        else this.error = res.message ?? 'Erreur';
        if (res.errors) {
          const first = Object.values(res.errors)[0];
          if (Array.isArray(first)) this.error = first[0];
        }
        this.loading = false;
      },
      error: (err) => {
        this.error =
          err.error?.message ??
          (err.error?.errors ? Object.values(err.error.errors).flat().join(' ') : null) ??
          err.message ??
          'Erreur réseau';
        this.loading = false;
      },
    });
  }
}

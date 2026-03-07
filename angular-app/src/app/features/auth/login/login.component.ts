import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';

@Component({
  selector: 'app-login',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule, RouterLink],
  templateUrl: './login.component.html',
  styleUrl: './login.component.scss',
})
export class LoginComponent {
  private fb = inject(FormBuilder);
  private auth = inject(AuthService);
  private router = inject(Router);

  form = this.fb.nonNullable.group({
    username: ['', Validators.required],
    password: ['', Validators.required],
  });
  error = '';
  loading = false;

  submit(): void {
    if (this.form.invalid || this.loading) return;
    this.error = '';
    this.loading = true;
    this.auth.login(this.form.getRawValue()).subscribe({
      next: (res) => {
        if (res.success) {
          const role = res.user?.role;
          if (role === 'Patient') this.router.navigate(['/patient-use-mobile']);
          else this.router.navigate(['/dashboard']);
        } else this.error = res.message ?? 'Erreur de connexion';
        this.loading = false;
      },
      error: (err) => {
        this.error =
          err.error?.message ?? err.message ?? 'Erreur réseau. Vérifiez que l\'API est démarrée.';
        this.loading = false;
      },
    });
  }
}

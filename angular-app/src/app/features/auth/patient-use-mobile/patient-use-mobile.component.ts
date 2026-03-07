import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';

@Component({
  selector: 'app-patient-use-mobile',
  standalone: true,
  template: `
    <div class="min-vh-100 d-flex align-items-center justify-content-center p-4 bg-light">
      <div class="card shadow border-0 text-center" style="max-width: 420px;">
        <div class="card-body p-4">
          <i class="bi bi-phone text-primary" style="font-size: 3rem;"></i>
          <h1 class="h5 mt-3 mb-2">Interface réservée aux médecins</h1>
          <p class="text-muted small mb-4">
            En tant que patient, utilisez l'application mobile pour votre suivi (température, douleur, photos pansement, messagerie).
          </p>
          <button type="button" class="btn btn-primary" (click)="logout()">Déconnexion</button>
        </div>
      </div>
    </div>
  `,
})
export class PatientUseMobileComponent {
  private auth = inject(AuthService);
  private router = inject(Router);

  logout(): void {
    this.auth.logout().subscribe(() => this.router.navigate(['/login']));
  }
}

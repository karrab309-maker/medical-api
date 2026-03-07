import { Routes } from '@angular/router';
import { authGuard } from './core/guards/auth.guard';
import { roleGuard } from './core/guards/role.guard';
import { doctorOrAdminGuard } from './core/guards/doctor-or-admin.guard';
import { MainLayoutComponent } from './features/layout/main-layout/main-layout.component';

export const routes: Routes = [
  { path: '', redirectTo: 'dashboard', pathMatch: 'full' },
  { path: 'login', loadComponent: () => import('./features/auth/login/login.component').then((m) => m.LoginComponent) },
  { path: 'register', loadComponent: () => import('./features/auth/register/register.component').then((m) => m.RegisterComponent) },
  { path: 'patient-use-mobile', loadComponent: () => import('./features/auth/patient-use-mobile/patient-use-mobile.component').then((m) => m.PatientUseMobileComponent), canActivate: [authGuard] },
  {
    path: '',
    component: MainLayoutComponent,
    canActivate: [authGuard, doctorOrAdminGuard],
    children: [
      { path: 'dashboard', loadComponent: () => import('./features/dashboard/dashboard.component').then((m) => m.DashboardComponent) },
      { path: 'patients', loadComponent: () => import('./features/patients/patient-list/patient-list.component').then((m) => m.PatientListComponent) },
      { path: 'patients/new', loadComponent: () => import('./features/patients/patient-form/patient-form.component').then((m) => m.PatientFormComponent) },
      { path: 'patients/:id/suivi', loadComponent: () => import('./features/patients/patient-suivi/patient-suivi.component').then((m) => m.PatientSuiviComponent) },
      { path: 'patients/:id/edit', loadComponent: () => import('./features/patients/patient-form/patient-form.component').then((m) => m.PatientFormComponent) },
      { path: 'patients/:id', loadComponent: () => import('./features/patients/patient-detail/patient-detail.component').then((m) => m.PatientDetailComponent) },
      { path: 'operations', loadComponent: () => import('./features/operations/operation-list/operation-list.component').then((m) => m.OperationListComponent) },
      { path: 'health-indicators', loadComponent: () => import('./features/health-indicators/health-indicator-list/health-indicator-list.component').then((m) => m.HealthIndicatorListComponent) },
      { path: 'alerts', loadComponent: () => import('./features/alerts/alert-list/alert-list.component').then((m) => m.AlertListComponent) },
      { path: 'notifications', loadComponent: () => import('./features/alerts/alert-list/alert-list.component').then((m) => m.AlertListComponent) },
      { path: 'reports', loadComponent: () => import('./features/reports/reports-list/reports-list.component').then((m) => m.ReportsListComponent) },
      { path: 'doctors', loadComponent: () => import('./features/doctors/doctor-list/doctor-list.component').then((m) => m.DoctorListComponent) },
      { path: 'profile', loadComponent: () => import('./features/profile/profile.component').then((m) => m.ProfileComponent) },
      { path: 'settings', loadComponent: () => import('./features/profile/profile.component').then((m) => m.ProfileComponent) },
      { path: 'messages', loadComponent: () => import('./features/messages/message-list/message-list.component').then((m) => m.MessageListComponent) },
      { path: 'users', loadComponent: () => import('./features/users/user-list/user-list.component').then((m) => m.UserListComponent), canActivate: [roleGuard(['Admin'])] },
    ],
  },
  { path: '**', redirectTo: 'dashboard' },
];

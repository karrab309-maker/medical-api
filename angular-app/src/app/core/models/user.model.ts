export interface User {
  id: number;
  name: string;
  username: string;
  email: string;
  role: 'Admin' | 'Doctor' | 'Patient';
  profile_photo_path?: string | null;
  profile_photo_url?: string | null;
}

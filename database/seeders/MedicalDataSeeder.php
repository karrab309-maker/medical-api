<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use App\Models\User;
use App\Models\Patient;
use App\Models\Operation;
use App\Models\HealthIndicator;
use App\Models\Alert;
use App\Models\Message;
use App\Models\Report;
use Carbon\Carbon;

class MedicalDataSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // 1. Create Users
        $admin = User::firstOrCreate(['username' => 'admin'], [
            'name' => 'System Admin',
            'email' => 'admin@medical.local',
            'password' => Hash::make('password123'),
            'role' => 'Admin',
        ]);

        $doctor = User::firstOrCreate(['username' => 'doctor'], [
            'name' => 'Dr. House',
            'email' => 'house@medical.local',
            'password' => Hash::make('password123'),
            'role' => 'Doctor',
        ]);

        $patientUser1 = User::firstOrCreate(['username' => 'johndoe'], [
            'name' => 'John Doe',
            'email' => 'john@patient.local',
            'password' => Hash::make('password123'),
            'role' => 'Patient',
        ]);

        $patientUser2 = User::firstOrCreate(['username' => 'janesmith'], [
            'name' => 'Jane Smith',
            'email' => 'jane@patient.local',
            'password' => Hash::make('password123'),
            'role' => 'Patient',
        ]);

        // 2. Create Patients linked to Users
        // Note: 'medical_history' is nullable in schema. 'age', 'gender' are required. 
        // 'address' and 'phone' are NOT in schema, so omitted.
        $patient1 = Patient::create([
            'user_id' => $patientUser1->id,
            'age' => 35,
            'gender' => 'Male',
            'medical_history' => 'Hypertension, Seasonal Allergies',
        ]);

        $patient2 = Patient::create([
            'user_id' => $patientUser2->id,
            'age' => 28,
            'gender' => 'Female',
            'medical_history' => 'Asthma',
        ]);

        // 3. Create Operations
        // Required: patient_id, doctor_id, operation_type, operation_date
        // Optional: notes
        Operation::create([
            'patient_id' => $patient1->id,
            'doctor_id' => $doctor->id,
            'operation_type' => 'Appendectomy',
            'notes' => 'Routine appendectomy procedure. Successful.',
            'operation_date' => Carbon::now()->subMonths(2),
        ]);

        Operation::create([
            'patient_id' => $patient2->id,
            'doctor_id' => $doctor->id,
            'operation_type' => 'Knee Arthroscopy',
            'notes' => 'Meniscus repair. Recovery ongoing.',
            'operation_date' => Carbon::now()->subWeeks(3),
        ]);

        // 4. Create Health Indicators
        // Required: patient_id, pain_level, temperature, dressing_status, recorded_at
        HealthIndicator::create([
            'patient_id' => $patient1->id,
            'pain_level' => 2,
            'temperature' => 37.5,
            'dressing_status' => 'Good',
            'recorded_at' => Carbon::now()->subHours(4),
        ]);

        HealthIndicator::create([
            'patient_id' => $patient1->id,
            'pain_level' => 1,
            'temperature' => 36.8,
            'dressing_status' => 'Good',
            'recorded_at' => Carbon::now()->subHours(20),
        ]);

        // For Patient 2 (High fever)
        HealthIndicator::create([
            'patient_id' => $patient2->id,
            'pain_level' => 5,
            'temperature' => 39.2,
            'dressing_status' => 'Needs Change',
            'recorded_at' => Carbon::now()->subHours(1),
        ]);

        // 5. Create Alerts
        // Required: patient_id, indicator_type, value, message, status
        // Status enum: ['new', 'acknowledged'] (default 'new')
        Alert::create([
            'patient_id' => $patient2->id,
            'indicator_type' => 'temperature',
            'value' => '39.2',
            'message' => 'High fever detected: 39.2 C',
            'status' => 'new',
            'created_at' => Carbon::now()->subHours(1),
        ]);

        Alert::create([
            'patient_id' => $patient1->id,
            'indicator_type' => 'pain_level',
            'value' => '8',
            'message' => 'High pain level reported',
            'status' => 'acknowledged',
            'created_at' => Carbon::now()->subDays(5),
            'updated_at' => Carbon::now()->subDays(4),
        ]);

        // 6. Create Messages
        Message::create([
            'sender_id' => $patientUser1->id,
            'receiver_id' => $doctor->id,
            'content' => 'Dr. House, I am feeling a bit dizzy after the medication.',
            'read_status' => false,
            'created_at' => Carbon::now()->subHours(2),
        ]);

        Message::create([
            'sender_id' => $doctor->id,
            'receiver_id' => $patientUser1->id,
            'content' => 'Please stop taking the medication immediately and come to the clinic.',
            'read_status' => true,
            'created_at' => Carbon::now()->subHours(1),
        ]);

        // 7. Create Reports
        Report::create([
            'patient_id' => $patient1->id,
            'generated_by' => $doctor->id, // Changed from doctor_id to generated_by
            'report_type' => 'Post-Operative Checkup', // Changed from title to report_type
            'content' => 'Patient is recovering well. Incision site clean. No signs of infection.',
            // 'generated_at' is timestamps (created_at) by default
            'created_at' => Carbon::now()->subMonth(1),
        ]);
    }
}

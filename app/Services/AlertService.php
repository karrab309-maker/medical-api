<?php

namespace App\Services;

use App\Models\Alert;
use App\Models\HealthIndicator;
use App\Models\Patient;

class AlertService
{
    /**
     * Check if a health indicator should trigger an alert and create one if needed
     */
    public function checkAndCreateAlert(HealthIndicator $indicator): ?Alert
    {
        if (!$indicator->shouldTriggerAlert()) {
            return null;
        }

        $alert = Alert::create([
            'patient_id' => $indicator->patient_id,
            'indicator_type' => $this->getIndicatorType($indicator),
            'value' => $this->getIndicatorValue($indicator),
            'message' => $indicator->getAlertMessage(),
            'status' => 'new',
        ]);

        // Here you could add notification logic (email, SMS, etc.)
        // For now, just return the alert

        return $alert;
    }

    /**
     * Get the type of indicator that triggered the alert
     */
    private function getIndicatorType(HealthIndicator $indicator): string
    {
        if ($indicator->pain_level > 7) {
            return 'pain_level';
        }

        if ($indicator->temperature > 38.5 || $indicator->temperature < 36.0) {
            return 'temperature';
        }

        if ($indicator->dressing_status === 'Infected') {
            return 'dressing_status';
        }

        return 'unknown';
    }

    /**
     * Get the value that triggered the alert
     */
    private function getIndicatorValue(HealthIndicator $indicator): string
    {
        if ($indicator->pain_level > 7) {
            return (string) $indicator->pain_level;
        }

        if ($indicator->temperature > 38.5 || $indicator->temperature < 36.0) {
            return (string) $indicator->temperature;
        }

        if ($indicator->dressing_status === 'Infected') {
            return $indicator->dressing_status;
        }

        return '';
    }

    /**
     * Get all active alerts for a patient
     */
    public function getActiveAlertsForPatient(int $patientId): \Illuminate\Database\Eloquent\Collection
    {
        return Alert::where('patient_id', $patientId)
            ->where('status', 'new')
            ->orderBy('created_at', 'desc')
            ->get();
    }

    /**
     * Acknowledge an alert
     */
    public function acknowledgeAlert(int $alertId): bool
    {
        $alert = Alert::find($alertId);
        if (!$alert) {
            return false;
        }

        $alert->acknowledge();
        return true;
    }
}

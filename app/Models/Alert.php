<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Alert extends Model
{
    use HasFactory;

    protected $fillable = [
        'patient_id',
        'indicator_type',
        'value',
        'message',
        'status',
    ];

    /**
     * Get the patient for this alert.
     */
    public function patient(): BelongsTo
    {
        return $this->belongsTo(Patient::class);
    }

    /**
     * Mark alert as acknowledged
     */
    public function acknowledge(): void
    {
        $this->update(['status' => 'acknowledged']);
    }

    /**
     * Check if alert is new
     */
    public function isNew(): bool
    {
        return $this->status === 'new';
    }

    /**
     * Check if alert is acknowledged
     */
    public function isAcknowledged(): bool
    {
        return $this->status === 'acknowledged';
    }
}

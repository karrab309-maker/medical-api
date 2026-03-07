<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Patient extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'first_name',
        'last_name',
        'age',
        'gender',
        'phone',
        'address',
        'medical_history',
        'diagnosis',
        'current_illness',
        'prescribed_treatment',
        'doctor_observations',
        'pre_op_report',
        'post_op_report',
    ];

    /**
     * Get the user associated with this patient.
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Get the operations for this patient.
     */
    public function operations(): HasMany
    {
        return $this->hasMany(Operation::class);
    }

    /**
     * Get the health indicators for this patient.
     */
    public function healthIndicators(): HasMany
    {
        return $this->hasMany(HealthIndicator::class);
    }

    /**
     * Get the alerts for this patient.
     */
    public function alerts(): HasMany
    {
        return $this->hasMany(Alert::class);
    }

    /**
     * Get the reports for this patient.
     */
    public function reports(): HasMany
    {
        return $this->hasMany(Report::class);
    }
}

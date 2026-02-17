<?php

namespace App\Http\Controllers;

use App\Models\Alert;
use App\Models\Patient;
use App\Services\AlertService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class AlertController extends Controller
{
    protected $alertService;

    public function __construct(AlertService $alertService)
    {
        $this->alertService = $alertService;
    }

    /**
     * Display a listing of alerts.
     * Doctors and admins see alerts for their patients, patients see their own alerts.
     */
    public function index(Request $request)
    {
        $user = Auth::user();

        if ($user->isAdmin() || $user->isDoctor()) {
            $query = Alert::with('patient.user');

            // Filter by patient if specified
            if ($request->has('patient_id')) {
                $query->where('patient_id', $request->patient_id);
            }

            // Filter by status
            if ($request->has('status')) {
                $query->where('status', $request->status);
            }

            $alerts = $query->orderBy('created_at', 'desc')->get();
        } else {
            // Patient sees their own alerts
            $patient = Patient::where('user_id', $user->id)->first();
            if ($patient) {
                $alerts = Alert::where('patient_id', $patient->id)
                    ->with('patient.user')
                    ->orderBy('created_at', 'desc')
                    ->get();
            } else {
                $alerts = [];
            }
        }

        return response()->json([
            'success' => true,
            'data' => $alerts
        ]);
    }

    /**
     * Display the specified alert.
     */
    public function show(string $id)
    {
        $user = Auth::user();
        $alert = Alert::with('patient.user')->find($id);

        if (!$alert) {
            return response()->json([
                'success' => false,
                'message' => 'Alert not found'
            ], 404);
        }

        // Check permissions
        if (!$user->isAdmin() &&
            !$user->isDoctor() &&
            $alert->patient->user_id !== $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized'
            ], 403);
        }

        return response()->json([
            'success' => true,
            'data' => $alert
        ]);
    }

    /**
     * Acknowledge an alert.
     */
    public function acknowledge(string $id)
    {
        $user = Auth::user();
        $alert = Alert::find($id);

        if (!$alert) {
            return response()->json([
                'success' => false,
                'message' => 'Alert not found'
            ], 404);
        }

        // Check permissions - only doctors, admins, or the patient can acknowledge
        if (!$user->isAdmin() &&
            !$user->isDoctor() &&
            $alert->patient->user_id !== $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized'
            ], 403);
        }

        if ($this->alertService->acknowledgeAlert($id)) {
            return response()->json([
                'success' => true,
                'message' => 'Alert acknowledged successfully'
            ]);
        }

        return response()->json([
            'success' => false,
            'message' => 'Failed to acknowledge alert'
        ], 500);
    }

    /**
     * Remove the specified alert.
     * Only admins can delete alerts.
     */
    public function destroy(string $id)
    {
        $user = Auth::user();

        if (!$user->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized'
            ], 403);
        }

        $alert = Alert::find($id);

        if (!$alert) {
            return response()->json([
                'success' => false,
                'message' => 'Alert not found'
            ], 404);
        }

        $alert->delete();

        return response()->json([
            'success' => true,
            'message' => 'Alert deleted successfully'
        ]);
    }
}

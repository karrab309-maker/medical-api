<?php

namespace App\Http\Controllers;

use App\Models\Patient;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Validator;

class PatientController extends Controller
{
    /**
     * Display a listing of patients.
     * Only doctors and admins can view all patients.
     * Patients can only view their own record.
     */
    public function index()
    {
        $user = Auth::user();

        if ($user->isAdmin() || $user->isDoctor()) {
            $patients = Patient::with('user')->get();
        } else {
            // Patients can only see their own record
            $patient = Patient::where('user_id', $user->id)->with('user')->first();
            $patients = $patient ? [$patient] : [];
        }

        return response()->json([
            'success' => true,
            'data' => $patients
        ]);
    }

    /**
     * Store a newly created patient.
     * Only admins and doctors can create patients.
     */
    public function store(Request $request)
    {
        $user = Auth::user();

        if (!$user->isAdmin() && !$user->isDoctor()) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'user_id' => 'required|exists:users,id',
            'first_name' => 'nullable|string|max:255',
            'last_name' => 'nullable|string|max:255',
            'age' => 'required|integer|min:0|max:150',
            'gender' => 'required|string|in:Male,Female,Other',
            'phone' => 'nullable|string|max:50',
            'address' => 'nullable|string',
            'medical_history' => 'nullable|string',
            'diagnosis' => 'nullable|string',
            'current_illness' => 'nullable|string',
            'prescribed_treatment' => 'nullable|string',
            'doctor_observations' => 'nullable|string',
            'pre_op_report' => 'nullable|string',
            'post_op_report' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        // Check if user already has a patient record
        if (Patient::where('user_id', $request->user_id)->exists()) {
            return response()->json([
                'success' => false,
                'message' => 'Patient record already exists for this user'
            ], 409);
        }

        $patient = Patient::create($request->only([
            'user_id', 'first_name', 'last_name', 'age', 'gender', 'phone', 'address',
            'medical_history', 'diagnosis', 'current_illness', 'prescribed_treatment',
            'doctor_observations', 'pre_op_report', 'post_op_report',
        ]));

        return response()->json([
            'success' => true,
            'message' => 'Patient created successfully',
            'data' => $patient->load('user')
        ], 201);
    }

    /**
     * Display the specified patient.
     */
    public function show(string $id)
    {
        $user = Auth::user();
        $patient = Patient::with(['user', 'operations.doctor', 'healthIndicators', 'alerts', 'reports'])->find($id);

        if (!$patient) {
            return response()->json([
                'success' => false,
                'message' => 'Patient not found'
            ], 404);
        }

        // Check permissions
        if (!$user->isAdmin() && !$user->isDoctor() && $patient->user_id !== $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized'
            ], 403);
        }

        return response()->json([
            'success' => true,
            'data' => $patient
        ]);
    }

    /**
     * Update the specified patient.
     * Seuls le médecin et l'admin peuvent modifier la fiche patient (CRUD total).
     * Le patient ne peut que consulter en lecture seule via l'API (show/index).
     */
    public function update(Request $request, string $id)
    {
        $user = Auth::user();
        $patient = Patient::find($id);

        if (!$patient) {
            return response()->json([
                'success' => false,
                'message' => 'Patient not found'
            ], 404);
        }

        // Permissions strictes : seul Médecin ou Admin peut modifier
        if (!$user->isAdmin() && !$user->isDoctor()) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized. Only Doctor or Admin can update patient data.'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'first_name' => 'nullable|string|max:255',
            'last_name' => 'nullable|string|max:255',
            'age' => 'sometimes|integer|min:0|max:150',
            'gender' => 'sometimes|string|in:Male,Female,Other',
            'phone' => 'nullable|string|max:50',
            'address' => 'nullable|string',
            'medical_history' => 'nullable|string',
            'diagnosis' => 'nullable|string',
            'current_illness' => 'nullable|string',
            'prescribed_treatment' => 'nullable|string',
            'doctor_observations' => 'nullable|string',
            'pre_op_report' => 'nullable|string',
            'post_op_report' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        $data = $request->only([
            'first_name', 'last_name', 'age', 'gender', 'phone', 'address',
            'medical_history', 'diagnosis', 'current_illness', 'prescribed_treatment',
            'doctor_observations', 'pre_op_report', 'post_op_report',
        ]);
        $patient->update($data);

        return response()->json([
            'success' => true,
            'message' => 'Patient updated successfully',
            'data' => $patient->load('user')
        ]);
    }

    /**
     * Remove the specified patient.
     * Only admins can delete patients.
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

        $patient = Patient::find($id);

        if (!$patient) {
            return response()->json([
                'success' => false,
                'message' => 'Patient not found'
            ], 404);
        }

        $patient->delete();

        return response()->json([
            'success' => true,
            'message' => 'Patient deleted successfully'
        ]);
    }
}

<?php

namespace App\Http\Controllers;

use App\Models\Operation;
use App\Models\Patient;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    /**
     * Statistiques pour le dashboard (patients, médecins, rendez-vous/opérations, alertes).
     */
    public function stats(Request $request)
    {
        $user = Auth::user();

        if (!$user->isAdmin() && !$user->isDoctor()) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        $patientsCount = Patient::count();
        $doctorsCount = User::where('role', 'Doctor')->count();
        $operationsCount = Operation::count();
        $alertsCount = \App\Models\Alert::where('status', '!=', 'acknowledged')->count();

        return response()->json([
            'success' => true,
            'data' => [
                'patients' => $patientsCount,
                'doctors' => $doctorsCount,
                'appointments' => $operationsCount,
                'alerts' => $alertsCount,
            ],
        ]);
    }

    /**
     * Données pour le graphique (évolution sur les 30 derniers jours).
     */
    public function chartData(Request $request)
    {
        $user = Auth::user();

        if (!$user->isAdmin() && !$user->isDoctor()) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        $days = (int) $request->get('days', 30);
        $days = min(max($days, 7), 90);

        $start = now()->subDays($days);

        $operationsByDay = Operation::query()
            ->where('operation_date', '>=', $start->format('Y-m-d'))
            ->select(DB::raw('DATE(operation_date) as date'), DB::raw('COUNT(*) as count'))
            ->groupBy('date')
            ->orderBy('date')
            ->pluck('count', 'date')
            ->toArray();

        $labels = [];
        $values = [];
        for ($i = $days - 1; $i >= 0; $i--) {
            $d = now()->subDays($i)->format('Y-m-d');
            $labels[] = \Carbon\Carbon::parse($d)->translatedFormat('d M');
            $values[] = $operationsByDay[$d] ?? 0;
        }

        return response()->json([
            'success' => true,
            'data' => [
                'labels' => $labels,
                'consultations' => $values,
            ],
        ]);
    }

    /**
     * Rendez-vous récents (opérations) pour le tableau du dashboard.
     */
    public function recentAppointments(Request $request)
    {
        $user = Auth::user();

        if (!$user->isAdmin() && !$user->isDoctor()) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        $limit = min((int) $request->get('limit', 10), 50);
        $operations = Operation::with(['patient.user', 'doctor'])
            ->orderBy('operation_date', 'desc')
            ->limit($limit)
            ->get();

        return response()->json([
            'success' => true,
            'data' => $operations,
        ]);
    }

    /**
     * Liste des médecins (pour la page Doctors).
     */
    public function doctors()
    {
        $user = Auth::user();

        if (!$user->isAdmin() && !$user->isDoctor()) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        $doctors = User::where('role', 'Doctor')
            ->orderBy('name')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $doctors,
        ]);
    }
}

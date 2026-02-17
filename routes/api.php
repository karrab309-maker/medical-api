<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\PatientController;
use App\Http\Controllers\OperationController;
use App\Http\Controllers\HealthIndicatorController;
use App\Http\Controllers\MessageController;
use App\Http\Controllers\AlertController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

// Public routes
Route::post('/auth/register', [AuthController::class, 'register']);
Route::post('/auth/login', [AuthController::class, 'login']);

// Protected routes
Route::middleware('auth:api')->group(function () {
    // Auth routes
    Route::post('/auth/logout', [AuthController::class, 'logout']);
    Route::post('/auth/refresh', [AuthController::class, 'refresh']);
    Route::get('/auth/me', [AuthController::class, 'me']);

    // Patient routes
    Route::apiResource('patients', PatientController::class);

    // Operation routes
    Route::apiResource('operations', OperationController::class);

    // Health Indicator routes
    Route::apiResource('health-indicators', HealthIndicatorController::class);

    // Message routes
    Route::apiResource('messages', MessageController::class);
    Route::patch('messages/{id}/read', [MessageController::class, 'markAsRead']);

    // Alert routes
    Route::apiResource('alerts', AlertController::class);
    Route::patch('alerts/{id}/acknowledge', [AlertController::class, 'acknowledge']);
});

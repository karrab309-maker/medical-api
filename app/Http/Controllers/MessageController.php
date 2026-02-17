<?php

namespace App\Http\Controllers;

use App\Models\Message;
use App\Models\Patient;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Validator;

class MessageController extends Controller
{
    /**
     * Display a listing of messages for the authenticated user.
     * Users can see messages they sent or received.
     */
    public function index()
    {
        $user = Auth::user();

        $messages = Message::where('sender_id', $user->id)
            ->orWhere('receiver_id', $user->id)
            ->with(['sender', 'receiver'])
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $messages
        ]);
    }

    /**
     * Store a newly created message.
     * Users can send messages to doctors or patients based on roles.
     */
    public function store(Request $request)
    {
        $user = Auth::user();

        $validator = Validator::make($request->all(), [
            'receiver_id' => 'required|exists:users,id|different:sender_id',
            'content' => 'required|string|max:1000',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        // Check if the receiver is appropriate based on roles
        $receiver = \App\Models\User::find($request->receiver_id);
        if (!$this->canSendMessageTo($user, $receiver)) {
            return response()->json([
                'success' => false,
                'message' => 'You cannot send messages to this user'
            ], 403);
        }

        $message = Message::create([
            'sender_id' => $user->id,
            'receiver_id' => $request->receiver_id,
            'content' => $request->content,
            'read_status' => false,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Message sent successfully',
            'data' => $message->load(['sender', 'receiver'])
        ], 201);
    }

    /**
     * Display the specified message.
     */
    public function show(string $id)
    {
        $user = Auth::user();
        $message = Message::with(['sender', 'receiver'])->find($id);

        if (!$message) {
            return response()->json([
                'success' => false,
                'message' => 'Message not found'
            ], 404);
        }

        // Check permissions
        if ($message->sender_id !== $user->id && $message->receiver_id !== $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized'
            ], 403);
        }

        // Mark as read if the user is the receiver
        if ($message->receiver_id === $user->id && !$message->read_status) {
            $message->markAsRead();
        }

        return response()->json([
            'success' => true,
            'data' => $message
        ]);
    }

    /**
     * Mark message as read.
     */
    public function markAsRead(string $id)
    {
        $user = Auth::user();
        $message = Message::find($id);

        if (!$message) {
            return response()->json([
                'success' => false,
                'message' => 'Message not found'
            ], 404);
        }

        if ($message->receiver_id !== $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized'
            ], 403);
        }

        $message->markAsRead();

        return response()->json([
            'success' => true,
            'message' => 'Message marked as read'
        ]);
    }

    /**
     * Remove the specified message.
     * Users can only delete their own messages.
     */
    public function destroy(string $id)
    {
        $user = Auth::user();
        $message = Message::find($id);

        if (!$message) {
            return response()->json([
                'success' => false,
                'message' => 'Message not found'
            ], 404);
        }

        if ($message->sender_id !== $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized'
            ], 403);
        }

        $message->delete();

        return response()->json([
            'success' => true,
            'message' => 'Message deleted successfully'
        ]);
    }

    /**
     * Check if a user can send a message to another user based on roles.
     */
    private function canSendMessageTo($sender, $receiver)
    {
        // Patients can send to doctors and admins
        if ($sender->isPatient()) {
            return $receiver->isDoctor() || $receiver->isAdmin();
        }

        // Doctors can send to patients, other doctors, and admins
        if ($sender->isDoctor()) {
            return $receiver->isPatient() || $receiver->isDoctor() || $receiver->isAdmin();
        }

        // Admins can send to anyone
        if ($sender->isAdmin()) {
            return true;
        }

        return false;
    }
}

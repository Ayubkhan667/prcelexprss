<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AccountDeletionRequest;
use App\Models\User;
use App\Support\AuditLogger;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class AccountDeletionRequestController extends Controller
{
    public function store(Request $request): JsonResponse
    {
        $payload = $request->validate([
            'reason' => ['nullable', 'string', 'max:1000'],
        ]);

        /** @var User $user */
        $user = $request->user();
        $reason = $this->normalizeOptionalString($payload['reason'] ?? null);

        try {
            $result = DB::transaction(function () use ($request, $user, $reason) {
                $existing = AccountDeletionRequest::query()
                    ->where('user_id', $user->id)
                    ->whereIn('status', AccountDeletionRequest::ACTIVE_STATUSES)
                    ->lockForUpdate()
                    ->latest('requested_at')
                    ->first();

                if ($existing) {
                    return [
                        'created' => false,
                        'request' => $existing,
                    ];
                }

                $accountDeletionRequest = AccountDeletionRequest::query()->create([
                    'user_id' => $user->id,
                    'status' => AccountDeletionRequest::STATUS_PENDING,
                    'source' => 'in_app',
                    'reason' => $reason,
                    'requested_at' => now(),
                ]);

                AuditLogger::record($request, [
                    'action' => 'account_deletion_request_submit',
                    'title' => 'Account deletion requested',
                    'description' => 'Account deletion request submitted for review.',
                    'target_type' => 'account_deletion_request',
                    'target_id' => (string) $accountDeletionRequest->getKey(),
                    'target_name' => (string) $user->getKey(),
                    'metadata' => [
                        'user_id' => $user->id,
                        'status' => $accountDeletionRequest->status,
                        'source' => $accountDeletionRequest->source,
                    ],
                ]);

                return [
                    'created' => true,
                    'request' => $accountDeletionRequest,
                ];
            });
        } catch (QueryException $exception) {
            $existing = AccountDeletionRequest::query()
                ->where('user_id', $user->id)
                ->whereIn('status', AccountDeletionRequest::ACTIVE_STATUSES)
                ->latest('requested_at')
                ->first();

            if ($existing) {
                return $this->duplicateResponse($existing);
            }

            throw $exception;
        }

        /** @var AccountDeletionRequest $accountDeletionRequest */
        $accountDeletionRequest = $result['request'];
        if (! $result['created']) {
            return $this->duplicateResponse($accountDeletionRequest);
        }

        return response()->json([
            'message' => 'Your account deletion request has been submitted for review.',
            'request' => $this->userPayload($accountDeletionRequest),
        ], 201);
    }

    public function me(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();

        $requests = AccountDeletionRequest::query()
            ->where('user_id', $user->id)
            ->orderByDesc('requested_at')
            ->get()
            ->map(fn (AccountDeletionRequest $accountDeletionRequest) => $this->userPayload($accountDeletionRequest))
            ->values();

        return response()->json($requests);
    }

    public function index(Request $request): JsonResponse
    {
        $request->validate([
            'status' => ['nullable', Rule::in(AccountDeletionRequest::ALL_STATUSES)],
        ]);

        $query = AccountDeletionRequest::query()
            ->with('user')
            ->orderByDesc('requested_at')
            ->orderByDesc('id');

        if ($request->filled('status')) {
            $query->where('status', $request->string('status'));
        }

        return response()->json(
            $query->get()
                ->map(fn (AccountDeletionRequest $accountDeletionRequest) => $this->adminPayload($accountDeletionRequest))
                ->values()
        );
    }

    public function update(Request $request, AccountDeletionRequest $accountDeletionRequest): JsonResponse
    {
        $payload = $request->validate([
            'status' => ['required', Rule::in(AccountDeletionRequest::ALL_STATUSES)],
            'admin_note' => ['nullable', 'string', 'max:2000'],
        ]);

        $currentStatus = (string) $accountDeletionRequest->status;
        $nextStatus = strtolower(trim((string) $payload['status']));
        if (! in_array($nextStatus, $this->allowedTransitions($currentStatus), true)) {
            return response()->json([
                'message' => "Status cannot change from {$currentStatus} to {$nextStatus}.",
                'error_code' => 'invalid_status_transition',
            ], 422);
        }

        /** @var User $admin */
        $admin = $request->user();
        $accountDeletionRequest->forceFill([
            'status' => $nextStatus,
            'reviewed_by' => $admin->id,
            'reviewed_at' => now(),
            'admin_note' => $this->normalizeOptionalString($payload['admin_note'] ?? null),
        ])->save();
        $accountDeletionRequest->loadMissing('user', 'reviewer');

        AuditLogger::record($request, [
            'action' => 'account_deletion_request_review',
            'title' => 'Account deletion request reviewed',
            'description' => "Account deletion request moved from {$currentStatus} to {$nextStatus}.",
            'target_type' => 'account_deletion_request',
            'target_id' => (string) $accountDeletionRequest->getKey(),
            'target_name' => (string) $accountDeletionRequest->user_id,
            'metadata' => [
                'user_id' => $accountDeletionRequest->user_id,
                'previous_status' => $currentStatus,
                'new_status' => $nextStatus,
                'reviewed_by' => $admin->id,
            ],
        ]);

        return response()->json([
            'message' => 'Account deletion request updated.',
            'request' => $this->adminPayload($accountDeletionRequest),
        ]);
    }

    private function duplicateResponse(AccountDeletionRequest $accountDeletionRequest): JsonResponse
    {
        return response()->json([
            'message' => 'You already have an active account deletion request.',
            'error_code' => 'active_request_exists',
            'request' => $this->userPayload($accountDeletionRequest),
        ], 409);
    }

    private function userPayload(AccountDeletionRequest $accountDeletionRequest): array
    {
        return [
            'id' => $accountDeletionRequest->getKey(),
            'status' => $accountDeletionRequest->status,
            'source' => $accountDeletionRequest->source,
            'reason' => $accountDeletionRequest->reason,
            'requested_at' => $accountDeletionRequest->requested_at?->toIso8601String(),
            'reviewed_at' => $accountDeletionRequest->reviewed_at?->toIso8601String(),
        ];
    }

    private function adminPayload(AccountDeletionRequest $accountDeletionRequest): array
    {
        $accountDeletionRequest->loadMissing('user', 'reviewer');

        return [
            'id' => $accountDeletionRequest->getKey(),
            'status' => $accountDeletionRequest->status,
            'source' => $accountDeletionRequest->source,
            'reason' => $accountDeletionRequest->reason,
            'requested_at' => $accountDeletionRequest->requested_at?->toIso8601String(),
            'reviewed_at' => $accountDeletionRequest->reviewed_at?->toIso8601String(),
            'reviewed_by' => $accountDeletionRequest->reviewed_by,
            'admin_note' => $accountDeletionRequest->admin_note,
            'user' => $accountDeletionRequest->user ? [
                'id' => $accountDeletionRequest->user->id,
                'name' => $accountDeletionRequest->user->name,
                'email' => $accountDeletionRequest->user->email,
                'role' => $accountDeletionRequest->user->role,
                'status' => $accountDeletionRequest->user->status,
            ] : null,
            'reviewer' => $accountDeletionRequest->reviewer ? [
                'id' => $accountDeletionRequest->reviewer->id,
                'name' => $accountDeletionRequest->reviewer->name,
                'email' => $accountDeletionRequest->reviewer->email,
            ] : null,
        ];
    }

    private function normalizeOptionalString(?string $value): ?string
    {
        $normalized = $value !== null ? trim($value) : null;

        return $normalized === null || $normalized === '' ? null : $normalized;
    }

    private function allowedTransitions(string $currentStatus): array
    {
        return match ($currentStatus) {
            AccountDeletionRequest::STATUS_PENDING => [
                AccountDeletionRequest::STATUS_APPROVED,
                AccountDeletionRequest::STATUS_REJECTED,
                AccountDeletionRequest::STATUS_CANCELLED,
            ],
            AccountDeletionRequest::STATUS_APPROVED => [
                AccountDeletionRequest::STATUS_COMPLETED,
                AccountDeletionRequest::STATUS_CANCELLED,
            ],
            default => [],
        };
    }
}

<?php

namespace Tests\Feature;

use App\Models\AccountDeletionRequest;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AccountDeletionRequestApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_authenticated_user_submits_request_successfully(): void
    {
        $user = User::factory()->create([
            'role' => 'staff',
            'status' => 'Active',
        ]);

        $this->withToken($user->createToken('phone')->plainTextToken)
            ->postJson('/api/account-deletion-requests', [
                'reason' => '  Need my account reviewed for deletion.  ',
            ])
            ->assertCreated()
            ->assertJsonPath('message', 'Your account deletion request has been submitted for review.')
            ->assertJsonPath('request.status', AccountDeletionRequest::STATUS_PENDING)
            ->assertJsonPath('request.source', 'in_app')
            ->assertJsonPath('request.reason', 'Need my account reviewed for deletion.');

        $this->assertDatabaseHas('account_deletion_requests', [
            'user_id' => $user->id,
            'status' => AccountDeletionRequest::STATUS_PENDING,
            'source' => 'in_app',
            'reason' => 'Need my account reviewed for deletion.',
        ]);
    }

    public function test_unauthenticated_user_is_rejected(): void
    {
        $this->postJson('/api/account-deletion-requests', [
            'reason' => 'Please remove me.',
        ])->assertUnauthorized();
    }

    public function test_duplicate_active_request_is_blocked(): void
    {
        $user = User::factory()->create([
            'role' => 'staff',
            'status' => 'Active',
        ]);
        AccountDeletionRequest::query()->create([
            'user_id' => $user->id,
            'status' => AccountDeletionRequest::STATUS_APPROVED,
            'source' => 'in_app',
            'reason' => 'Existing request',
            'requested_at' => now()->subDay(),
            'reviewed_at' => now()->subHours(20),
        ]);

        $this->withToken($user->createToken('phone')->plainTextToken)
            ->postJson('/api/account-deletion-requests', [
                'reason' => 'Another request',
            ])
            ->assertConflict()
            ->assertJsonPath('message', 'You already have an active account deletion request.')
            ->assertJsonPath('error_code', 'active_request_exists');
    }

    public function test_user_cannot_submit_request_for_another_account(): void
    {
        $user = User::factory()->create([
            'role' => 'staff',
            'status' => 'Active',
        ]);
        $otherUser = User::factory()->create([
            'role' => 'staff',
            'status' => 'Active',
        ]);

        $this->withToken($user->createToken('phone')->plainTextToken)
            ->postJson('/api/account-deletion-requests', [
                'user_id' => $otherUser->id,
                'reason' => 'Attempted override',
            ])
            ->assertCreated()
            ->assertJsonPath('request.status', AccountDeletionRequest::STATUS_PENDING);

        $this->assertDatabaseHas('account_deletion_requests', [
            'user_id' => $user->id,
            'reason' => 'Attempted override',
        ]);
        $this->assertDatabaseMissing('account_deletion_requests', [
            'user_id' => $otherUser->id,
            'reason' => 'Attempted override',
        ]);
    }

    public function test_user_cannot_set_status_manually(): void
    {
        $user = User::factory()->create([
            'role' => 'staff',
            'status' => 'Active',
        ]);

        $this->withToken($user->createToken('phone')->plainTextToken)
            ->postJson('/api/account-deletion-requests', [
                'status' => AccountDeletionRequest::STATUS_APPROVED,
                'reason' => 'Please remove me.',
            ])
            ->assertCreated()
            ->assertJsonPath('request.status', AccountDeletionRequest::STATUS_PENDING);

        $this->assertDatabaseHas('account_deletion_requests', [
            'user_id' => $user->id,
            'status' => AccountDeletionRequest::STATUS_PENDING,
        ]);
    }

    public function test_normal_user_cannot_access_admin_list(): void
    {
        $user = User::factory()->create([
            'role' => 'staff',
            'status' => 'Active',
        ]);

        $this->withToken($user->createToken('phone')->plainTextToken)
            ->getJson('/api/admin/account-deletion-requests')
            ->assertForbidden();
    }

    public function test_admin_can_list_requests(): void
    {
        $admin = User::factory()->create([
            'role' => 'admin',
            'status' => 'Active',
        ]);
        $staffUser = User::factory()->create([
            'role' => 'staff',
            'status' => 'Active',
        ]);
        AccountDeletionRequest::query()->create([
            'user_id' => $staffUser->id,
            'status' => AccountDeletionRequest::STATUS_PENDING,
            'source' => 'in_app',
            'reason' => 'List me',
            'requested_at' => now(),
        ]);

        $this->withToken($admin->createToken('desktop')->plainTextToken)
            ->getJson('/api/admin/account-deletion-requests')
            ->assertOk()
            ->assertJsonCount(1)
            ->assertJsonPath('0.status', AccountDeletionRequest::STATUS_PENDING)
            ->assertJsonPath('0.user.id', $staffUser->id);
    }

    public function test_admin_can_update_status_safely(): void
    {
        $admin = User::factory()->create([
            'role' => 'admin',
            'status' => 'Active',
        ]);
        $staffUser = User::factory()->create([
            'role' => 'staff',
            'status' => 'Active',
        ]);
        $accountDeletionRequest = AccountDeletionRequest::query()->create([
            'user_id' => $staffUser->id,
            'status' => AccountDeletionRequest::STATUS_PENDING,
            'source' => 'in_app',
            'reason' => 'Update me',
            'requested_at' => now(),
        ]);

        $this->withToken($admin->createToken('desktop')->plainTextToken)
            ->patchJson("/api/admin/account-deletion-requests/{$accountDeletionRequest->id}", [
                'status' => AccountDeletionRequest::STATUS_APPROVED,
                'admin_note' => 'Identity verified',
            ])
            ->assertOk()
            ->assertJsonPath('request.status', AccountDeletionRequest::STATUS_APPROVED)
            ->assertJsonPath('request.reviewed_by', $admin->id)
            ->assertJsonPath('request.admin_note', 'Identity verified');

        $this->assertDatabaseHas('account_deletion_requests', [
            'id' => $accountDeletionRequest->id,
            'status' => AccountDeletionRequest::STATUS_APPROVED,
            'reviewed_by' => $admin->id,
            'admin_note' => 'Identity verified',
        ]);
    }

    public function test_invalid_status_transition_is_rejected(): void
    {
        $admin = User::factory()->create([
            'role' => 'admin',
            'status' => 'Active',
        ]);
        $staffUser = User::factory()->create([
            'role' => 'staff',
            'status' => 'Active',
        ]);
        $accountDeletionRequest = AccountDeletionRequest::query()->create([
            'user_id' => $staffUser->id,
            'status' => AccountDeletionRequest::STATUS_APPROVED,
            'source' => 'in_app',
            'reason' => 'Approved request',
            'requested_at' => now()->subDay(),
            'reviewed_at' => now()->subHours(20),
            'reviewed_by' => $admin->id,
        ]);

        $this->withToken($admin->createToken('desktop')->plainTextToken)
            ->patchJson("/api/admin/account-deletion-requests/{$accountDeletionRequest->id}", [
                'status' => AccountDeletionRequest::STATUS_PENDING,
            ])
            ->assertUnprocessable()
            ->assertJsonPath('error_code', 'invalid_status_transition');
    }

    public function test_rate_limiting_works(): void
    {
        $user = User::factory()->create([
            'role' => 'staff',
            'status' => 'Active',
        ]);
        $token = $user->createToken('phone')->plainTextToken;

        $this->withToken($token)
            ->postJson('/api/account-deletion-requests', [
                'reason' => 'First attempt',
            ])
            ->assertCreated();

        $this->withToken($token)
            ->postJson('/api/account-deletion-requests', [
                'reason' => 'Second attempt',
            ])
            ->assertConflict();

        $this->withToken($token)
            ->postJson('/api/account-deletion-requests', [
                'reason' => 'Third attempt',
            ])
            ->assertConflict();

        $this->withToken($token)
            ->postJson('/api/account-deletion-requests', [
                'reason' => 'Fourth attempt',
            ])
            ->assertTooManyRequests()
            ->assertJsonPath('message', 'Too many attempts. Please wait and try again later.');
    }
}

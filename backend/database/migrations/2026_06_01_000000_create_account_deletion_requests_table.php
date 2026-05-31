<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('account_deletion_requests', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')
                ->constrained('users')
                ->restrictOnDelete();
            $table->string('status')->default('pending')->index();
            $table->string('source')->default('in_app');
            $table->text('reason')->nullable();
            $table->dateTime('requested_at')->index();
            $table->dateTime('reviewed_at')->nullable();
            $table->foreignId('reviewed_by')
                ->nullable()
                ->constrained('users')
                ->nullOnDelete();
            $table->text('admin_note')->nullable();
            $table->timestamps();

            $table->index(['user_id', 'status'], 'account_deletion_requests_user_status_index');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('account_deletion_requests');
    }
};

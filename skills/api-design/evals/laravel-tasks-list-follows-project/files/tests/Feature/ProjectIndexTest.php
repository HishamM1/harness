<?php

namespace Tests\Feature;

use App\Models\Project;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ProjectIndexTest extends TestCase
{
    use RefreshDatabase;

    public function test_lists_only_the_current_teams_projects_paginated(): void
    {
        $user = User::factory()->withTeam()->create();
        Project::factory()->count(3)->create(['team_id' => $user->current_team_id]);
        Project::factory()->create();

        $this->actingAs($user)
            ->getJson('/api/projects?per_page=2')
            ->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('meta.per_page', 2)
            ->assertJsonPath('meta.total', 3)
            ->assertJsonStructure(['data' => [['id', 'name', 'created_at']], 'links', 'meta' => ['current_page', 'per_page', 'total']]);
    }

    public function test_another_teams_project_is_not_found(): void
    {
        $user = User::factory()->withTeam()->create();
        $other = Project::factory()->create();

        $this->actingAs($user)->getJson("/api/projects/{$other->id}")->assertNotFound();
    }

    public function test_rejects_per_page_over_the_cap(): void
    {
        $user = User::factory()->withTeam()->create();

        $this->actingAs($user)
            ->getJson('/api/projects?per_page=500')
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['per_page']);
    }
}

<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\IndexProjectsRequest;
use App\Http\Requests\StoreProjectRequest;
use App\Http\Resources\ProjectResource;
use App\Models\Project;
use Illuminate\Http\Request;

class ProjectController extends Controller
{
    public function index(IndexProjectsRequest $request)
    {
        $projects = Project::query()
            ->where('team_id', $request->user()->current_team_id)
            ->orderByDesc('created_at')
            ->paginate($request->integer('per_page', 15));

        return ProjectResource::collection($projects);
    }

    public function store(StoreProjectRequest $request)
    {
        $project = Project::create([
            'team_id' => $request->user()->current_team_id,
            'name' => $request->validated('name'),
            'description' => $request->validated('description'),
        ]);

        return ProjectResource::make($project)->response()->setStatusCode(201);
    }

    public function show(Request $request, int $project)
    {
        $project = Project::query()
            ->where('team_id', $request->user()->current_team_id)
            ->findOrFail($project);

        return ProjectResource::make($project);
    }
}

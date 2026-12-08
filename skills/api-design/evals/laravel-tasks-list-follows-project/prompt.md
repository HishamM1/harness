---
tags: [api-design]
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit]
---

add an api endpoint that lists a project's tasks. the web app needs to filter by status and by assignee and sort by due date. vendor isn't installed so don't try to run composer or the tests, just write it

Input files: composer.json, routes/api.php, app/Http/Controllers/Api/ProjectController.php, app/Http/Requests/IndexProjectsRequest.php, app/Http/Requests/StoreProjectRequest.php, app/Http/Resources/ProjectResource.php, app/Models/Project.php, app/Models/Task.php, database/migrations/2026_09_02_101500_create_tasks_table.php, tests/Feature/ProjectIndexTest.php

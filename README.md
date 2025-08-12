# grind


Show us Jason.

```json

{
    "goals" : [
        {
            "name" : "pushups",
            "type" : "count",
            "targetReps" : 30,
            "unit" : "reps",
            "days" : [1, 2, 3, 4, 5, 6, 7],
        },
        {
            "name" : "run",
            "type" : "distance",
            "targetReps" : 10.0, // miles should allow float
            "unit" : "miles",
            "days" : [1, 3, 5, 6],
        },
        {
            "name" : "swim",
            "type" : "distance",
            "targetReps" : 1200,
            "unit" : "yards",
            "days" : [2, 4, 7],
        },
    ],
    "logs" : [
        // example log:
        {
            "goal" : "pushups",
            "reps" : 30,
            "timestamp" : 0,
        }
    ]
}

```
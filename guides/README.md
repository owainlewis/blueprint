# Blueprint guides

These guides explain how to use Blueprint without repeating the full skill instructions.

- [Set up verification](verification.md) shows how to test and review agent work in any repository.
- [Choosing the right skill](choosing-a-skill.md) explains where each skill starts and stops.
- [Common Blueprint workflows](workflows.md) shows useful paths through the skills for different kinds of work.
- [The modern agentic coding workflow](modern-agentic-workflow.md) shows how to separate deterministic checks (`./check.sh`) and a baseline delivery playbook (`WORKFLOW.md`) from opt-in skills.
- [Goal-driven recursive self-improvement loops](rsi-goal-loops.md) shows how to run bounded autonomous improvement sessions backed by `principles.md`.
- [Machinist 15-PR case study](machinist-15-pr-case-study.md) documents verified metrics, caught bugs, and lessons from a real 15-PR autonomous run.
- [Workflow and RSI templates](../templates/README.md) provides copy-paste `AGENTS.md`, `WORKFLOW.md`, `principles.md`, check scripts, PR template, and prompts for target repositories.

The `SKILL.md` file inside each skill remains the authority for that skill. The guides help a person choose a path, and `templates/` provides optional starter files to copy into your own repositories. Neither adds extra rules for Blueprint itself.

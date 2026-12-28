# Clean-up between milestones 6 and 7

Before adding builders, we compared the code with Godot's own guidelines and fixed what didn't match. The game plays exactly as before. That is what **refactoring** means: changing how code is written without changing what it does.

## 1. Tests you can trust

**A crashed test looked like a passed one.** When a script hits an error, Godot prints a message and leaves the function. The test runner only counted wrong answers, so a test that crashed after its first check was reported as "ok".

The runner now listens to Godot's error messages with a `Logger`, and any error fails the test. To be sure it stays that way, `tests/must_fail` holds four tests that are broken on purpose. GitHub runs them on every change, and stops if they *don't* fail.

**The game screen had no tests.** The rules were well covered, but both bugs in the task list were in the interface. `tests/test_game_screen.gd` now opens the real game, moves a pretend mouse, clicks and presses keys.

To check the new tests, we put both old bugs back for a moment. Each one was caught. A test you have never seen fail hasn't proved anything yet.

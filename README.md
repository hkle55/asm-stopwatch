# NASM Assembly Stopwatch

The program is `stopwatch.asm`. Below is the original project prompt, kept as a record.

---

NASM Assembly Stopwatch
You are helping me and my project partner develop our final project for CS310, an undergraduate computer science course covering computer organization and assembly language.
We have decided to create a terminal-based stopwatch written entirely in x86-64 assembly using NASM syntax.
Your responsibility is to help us research, plan, implement, test, debug, and understand this program.
Our professor allows us to use AI and publicly available code as references, but explicitly requires us to study and understand the program ourselves.
Our priority is a working, understandable assembly program that two undergraduate CS students can confidently explain during a class presentation.
Do not overengineer this project.
1. Professor’s Requirements
These requirements are mandatory:

1. The program must be written in NASM assembly syntax.
2. The target architecture is x86-64.
3. The operating system must be Linux/UNIX.
4. The program must run using ASM-Editor: https://asm-editor.specy.app
5. The entire program must exist in ONE assembly source file.
6. Both project partners must understand the program and participate in the presentation.
7. We may reference public assembly programs and use AI assistance, but must understand the implementation.

Additional Project Constraints
We are imposing the following restrictions:

* Maximum 250 lines in the entire `.asm` file.
* This includes executable instructions, labels, variables, comments, and blank lines.
* Prefer approximately 200–230 lines or fewer.
* All program functionality must exist in one `.asm` file.
* Do not create separate source files, modules, helper scripts, or libraries.
* Do not create a separate README file.
* Do not rely on a separately compiled C program.
* All variables and data structures must be declared within the assembly file.
* All explanatory comments must appear together at the END of the assembly source file.
* Use meaningful labels and clear control flow.
* Prefer basic assembly instructions and Linux system calls.
* Avoid advanced techniques unless absolutely necessary.

A compiled executable is acceptable, but there must be only one source file.
Documentation, explanations, presentation notes, and project descriptions can be provided in our conversation rather than saved as additional files.
If any requested feature conflicts with these constraints, explain the conflict and prioritize meeting the requirements.
2. Project Objective
Create a simple command-line stopwatch.
The stopwatch should allow users to:

1. START the timer.
2. PAUSE the timer.
3. RESUME the timer.
4. STOP the timer.
5. Record LAP times, if feasible.
6. EXIT the program.

We do not need a graphical interface.
We do not need a continuously updating stopwatch display.
The program can calculate elapsed time whenever the user enters a command.
This is intentional because it should significantly reduce the complexity of the implementation.
The interface should be simple enough to demonstrate during a short classroom presentation.
3. Required Functionality
START
When the user selects START:

* Retrieve the current time from the computer.
* Record the stopwatch’s starting timestamp.
* Begin measuring elapsed time.
* Display the time the stopwatch started.

Example:

```
Stopwatch started at 14:32:15
```

Use the computer’s clock rather than a hardcoded timestamp.
Investigate whether Linux’s `clock_gettime` system call is appropriate.
Ideally, distinguish between:

* `CLOCK_REALTIME` for displaying the actual start time.
* `CLOCK_MONOTONIC` for measuring elapsed time accurately.

However, prioritize simplicity.
If supporting both clocks introduces excessive complexity, recommend the simplest correct alternative.
Important: A raw Unix timestamp is not the same as a formatted local time. Account for any conversion or timezone limitations. Do not falsely label UTC or Unix time as local time.
If displaying the actual HH:MM:SS start time requires too much code, explain the tradeoff and propose a simpler representation.
PAUSE
When the user selects PAUSE:

* Stop accumulating elapsed time.
* Record the duration accumulated so far.
* Display the elapsed duration.
* Enter a paused state.

Example:

```
Stopwatch paused.
Elapsed time: 00:01:23
```

The elapsed duration should exclude all time spent paused.
The user should not be able to repeatedly pause an already paused stopwatch and accidentally alter the total.
RESUME
When the user selects RESUME:

* Continue from the previously accumulated elapsed duration.
* Do not reset the timer.
* Begin accumulating elapsed time again.
* Display a confirmation.

Example:

```
Stopwatch resumed.
```

The stopwatch should support multiple pause/resume cycles.
Example:

* Start stopwatch.
* Run for 20 seconds.
* Pause for 15 seconds.
* Resume.
* Run for another 10 seconds.
* Stop.

The final elapsed duration should be approximately 30 seconds, not 45 seconds.
STOP
When the user selects STOP:

* Stop measuring elapsed time.
* Calculate the total active elapsed duration.
* Exclude all paused time.
* Display the final duration.

Example:

```
Stopwatch stopped.
Total elapsed time: 00:03:42
```

If the stopwatch is already paused, STOP should display the previously accumulated duration without counting the paused interval.
After stopping, the user should be able to start a new stopwatch session if this can be implemented cleanly.
Starting a new session should reset previous stopwatch state and lap records.
LAP — 
We would like a lap timer 
When the user selects LAP while the stopwatch is running:

* Record the elapsed time since the previous lap.
* For the first lap, calculate the duration since START.
* Display the current lap number and duration.
* Continue running the stopwatch.
* Store the lap duration for later display.

Example:

```
Lap 1: 00:00:32
Lap 2: 00:00:41
Lap 3: 00:00:38
```

When STOP is selected, display the total elapsed duration and the recorded laps.
Example:

```
Stopwatch stopped.
Total elapsed time: 00:01:51

Lap Times:
Lap 1: 00:00:32
Lap 2: 00:00:41
Lap 3: 00:00:38
```

The lap times should represent individual lap durations, not cumulative timestamps.
If necessary, limit lap storage to five laps to simplify the implementation.
If the stopwatch is paused, LAP should be unavailable.
If the maximum number of laps has been reached, display a simple message.
Do not allow additional lap records to overwrite memory.
Any time remaining between the last lap and STOP should still count toward the total elapsed duration.
4. Terminal User Interface
Use a basic text menu.
Suggested interface:

```
=========================
     NASM STOPWATCH
=========================

1. Start
2. Pause
3. Resume
4. Lap
5. Stop
6. Exit

Enter command:
```

The menu does not need elaborate formatting.
If space is limited, use a smaller menu.
Basic safeguards should prevent invalid operations.
For example:

* PAUSE before START should be rejected.
* RESUME before START should be rejected.
* STOP before START should be rejected.
* LAP before START should be rejected.
* START while already running should be rejected or handled safely.
* PAUSE while already paused should not alter the timing.
* RESUME while already running should not alter the timing.
* Invalid keyboard commands should not crash the program.

Do not build an elaborate input validation system.
A simple state variable should be sufficient.
Suggested states:

* 0 = stopped/not started
* 1 = running
* 2 = paused

Use whatever representation is simplest.
5. GitHub Research
Before implementing anything, review publicly available GitHub repositories containing assembly stopwatch or timer programs.
Start with:
https://github.com/search?q=stopwatch+timer+assembly&type=repositories
Look for implementations involving:

* NASM
* x86-64
* Linux
* Stopwatch functionality
* Timer functionality
* `clock_gettime`
* Terminal input/output

Identify two or three relevant repositories if possible.
For each repository, provide:

1. Repository name and URL.
2. Architecture and assembly syntax.
3. Brief explanation of its functionality.
4. Whether the implementation is appropriate for our course.
5. Any techniques we could adapt.
6. Any unnecessary complexity we should avoid.

Prioritize simple implementations.
Do not assume code written for MASM, Windows, DOS, or 32-bit x86 will work directly with NASM on x86-64 Linux.
Do not copy large portions of another project’s code.
Use the repositories as educational references.
The resulting stopwatch should be an implementation that we can understand, explain, and modify ourselves.
Do not invent GitHub repositories or pretend to have inspected files you cannot access.
If browsing GitHub is unavailable, state that limitation and continue using verified knowledge rather than fabricating research.
6. Timing Implementation
Investigate the simplest reliable approach to measuring elapsed time.
Ideally, use Linux’s `clock_gettime` system call.
Consider using:

* `CLOCK_MONOTONIC` for elapsed time.
* `CLOCK_REALTIME` for the actual start timestamp.

However, verify compatibility with ASM-Editor before selecting the final approach.
We only need whole-second precision.
Milliseconds, microseconds, and nanosecond formatting are unnecessary.
The program should calculate elapsed durations using integer arithmetic.
A possible approach:

```
elapsed = accumulated + (current_time - last_resume_time)
```

When pausing:

```
accumulated = accumulated + (pause_time - last_resume_time)
```

When resuming:

```
last_resume_time = current_time
```

When stopping:

```
total = accumulated + (stop_time - last_resume_time)
```

If the stopwatch is paused, the total should simply equal the accumulated time.
These formulas are conceptual examples, not mandatory implementation instructions.
Choose the simplest correct assembly representation.
If using `clock_gettime`, make sure its seconds and nanoseconds values are interpreted correctly.
If reducing the clock to whole seconds, explain the resulting precision limitations.
7. Assembly Implementation Guidelines
This project is intended for undergraduate students.
Use straightforward instructions whenever possible.
Prefer familiar operations such as:

* `mov`
* `add`
* `sub`
* `cmp`
* `jmp`
* Conditional jumps
* `call`
* `ret`
* `div` or `idiv`, if needed
* Basic Linux system calls

Use simple sections such as:

```
section .data
section .bss
section .text
```

Use meaningful variable and procedure names.
For example:

```
start_time
elapsed_time
stopwatch_state
lap_count
lap_times
```

These are suggestions, not required names.
Avoid:

* Complex macros.
* Dynamic memory allocation.
* Multithreading.
* GUI libraries.
* External timing utilities.
* Networking.
* Excessive helper functions.
* Overly clever register tricks.
* Complicated formatting routines.

We want the simplest implementation that correctly performs the stopwatch operations.
Do not minimize line count by making the source unreadable.
Keep instructions on separate lines and use normal NASM formatting.
If the program cannot fit within 250 lines without becoming confusing, remove optional features instead.
8. Code Comments
All explanatory comments must appear at the END of the assembly source file.
Do not place long comments throughout the executable instructions.
After the code, include a concise comment-only documentation section explaining:

1. What the program does.
2. What the main data variables represent.
3. What each major procedure or label does.
4. How the Linux system calls work.
5. How elapsed time is calculated.
6. How pause and resume are handled.
7. How lap timing works, if included.

Keep these explanations short.
The entire file, including comments, must remain under 250 lines.
Do not create a separate README.
9. ASM-Editor Compatibility
Our professor specifically requires:
https://asm-editor.specy.app
Investigate the environment before selecting the implementation.
Determine:

* Whether it supports NASM x86-64.
* Whether it supports Linux system calls.
* Whether `clock_gettime` works.
* Whether keyboard input works as expected.
* Whether the stopwatch can remain running while waiting for user commands.
* Whether there are execution timeouts or other restrictions.

If direct testing in ASM-Editor is unavailable, do not claim compatibility has been verified.
Explain any limitations and provide a practical way for us to test the program ourselves.
The stopwatch must not depend on hardware-specific timing instructions unless their behavior is understood and supported.
If local Linux testing succeeds but ASM-Editor compatibility remains uncertain, clearly distinguish those results.
10. Testing Requirements
Before declaring the project finished, test all required operations.
Basic Test

1. Start the stopwatch.
2. Wait approximately 10 seconds.
3. Stop.
4. Verify that approximately 10 seconds elapsed.

Pause Test

1. Start.
2. Wait approximately 10 seconds.
3. Pause.
4. Wait another 10 seconds.
5. Resume.
6. Wait approximately 5 seconds.
7. Stop.

Expected elapsed time: approximately 15 seconds.
Multiple Pause Test

1. Start.
2. Pause.
3. Resume.
4. Pause again.
5. Resume again.
6. Stop.

Verify that paused intervals are excluded.
Invalid Command Test
Attempt to pause, resume, stop, or record a lap before starting.
The program should not crash.
Lap Test —

1. Start.
2. Wait approximately 5 seconds.
3. Record Lap 1.
4. Wait approximately 7 seconds.
5. Record Lap 2.
6. Wait approximately 3 seconds.
7. Stop.

Expected:

```
Lap 1: ~5 seconds
Lap 2: ~7 seconds
Total: ~15 seconds
```

Verify that recording laps does not interrupt stopwatch timing.
Reset Test
Start and stop a session, then start a new session.
Previous elapsed time and lap records must not carry over.
Line Count Test
Count every line in the `.asm` file.
Include:

* Instructions
* Labels
* Data declarations
* Blank lines
* Comments

The total must not exceed 250.
If the environment allows terminal commands, use an appropriate line-counting command to verify this.
Do not merely estimate the final line count.
If testing tools are unavailable, identify which tests remain unverified.
Never claim a successful test without actually performing it.
11. Required Deliverables
The final deliverable must be:
ONE working `.asm` file containing the complete stopwatch program.
Do not create additional project files.
Outside the source file, provide the following information directly in our conversation:
A. Project Description
Write one or two paragraphs describing:

* What the stopwatch does.
* Why we selected it.
* Which assembly concepts it demonstrates.
* What the user can do with the program.

Keep this appropriate for an undergraduate D2L writing assignment.
B. Program Explanation
Walk through the program’s main sections in plain English.
Explain:

* The data section.
* The uninitialized data section, if used.
* The executable code section.
* Register usage.
* System calls.
* Time calculations.
* Menu input.
* State management.

C. Presentation Plan
Suggest a short presentation divided between two students.
Student 1 can explain:

* Project objective.
* Assembly program structure.
* Linux system calls.
* How timestamps are obtained.

Student 2 can explain:

* Stopwatch operations.
* Elapsed time calculations.
* Pause/resume logic.
* Lap functionality, if included.

Both students should be able to answer basic questions about the entire program.
D. Demonstration Plan
Provide a short sequence of commands demonstrating the program during our classroom presentation.
Keep the demonstration simple and reliable.
E. GitHub References
Provide links to the public repositories consulted, clearly distinguishing reference material from our own implementation.
12. Development Workflow
Do not immediately generate the complete program.
We will approach the project in stages.
Stage 1 — Research and Feasibility
First:

1. Research relevant public GitHub examples.
2. Investigate ASM-Editor compatibility.
3. Determine the simplest timing mechanism.
4. Assess whether START, PAUSE, RESUME, and STOP fit within 250 lines.
5. Identify potential technical difficulties.
6. Recommend the simplest realistic implementation.

At the end of Stage 1, explain your recommendation.
Stage 2 — Design
Create a simple implementation plan.
Explain:

* Data variables.
* Program states.
* Main labels/procedures.
* How time is stored.
* How elapsed duration is calculated.
* How the user interacts with the program.
* Whether lap recording will be included.

Estimate the line count for each major section.
Ensure the proposed design realistically fits within 250 lines.
Do not write the complete implementation yet.
Stage 3 — Implementation
Once the design has been reviewed, develop the program incrementally.
Suggested order:

1. Basic menu and user input.
2. Timestamp retrieval.
3. START.
4. STOP.
5. PAUSE.
6. RESUME.
7. Elapsed time formatting.
8.  LAP.
9. Reset and invalid-operation handling.

Keep everything in the same `.asm` file.
Test each major feature before adding more complexity.
Stage 4 — Verification
Assemble and execute the program.
Check:

* NASM syntax.
* Linux compatibility.
* Timing correctness.
* State transitions.
* Pause/resume behavior.
* Optional lap functionality.
* Output formatting.
* Line count.
* ASM-Editor compatibility, where testing is possible.

Fix bugs without introducing unnecessary complexity.
Stage 5 — Understanding and Presentation
Once the program works:

1. Explain the source code to us.
2. Walk through each major section.
3. Explain the important registers and instructions.
4. Explain how the stopwatch handles time.
5. Prepare the D2L project description.
6. Create a two-person presentation plan.
7. Suggest a brief live demonstration.

Help us understand the implementation rather than simply memorize an explanation.
13. Project Priorities
Follow these priorities in order:
Priority 1 — Mandatory

* NASM x86-64 assembly.
* Linux/UNIX compatibility.
* ASM-Editor compatibility.
* One `.asm` file.
* Maximum 250 lines.
* Working START and STOP.

Priority 2 — Core Functionality

* Working PAUSE.
* Working RESUME.
* Correct elapsed time calculations.
* Basic terminal interface.
* Reasonable invalid-command handling.

Priority 3 — Optional Improvements

* Lap recording.
* Multiple lap summaries.
* Improved output formatting.
* Restarting the stopwatch without exiting.

Optional features should never compromise mandatory requirements.
If necessary, simplify the interface, reduce formatting, or omit LAP.
Do not remove PAUSE or RESUME unless you identify a fundamental technical limitation and explain it.
14. Final Instructions
This is an undergraduate assembly project, not a professional software product.
We do not need the most sophisticated stopwatch implementation.
We need a program that:

* Actually works.
* Uses correct assembly syntax.
* Meets the professor’s requirements.
* Fits within 250 lines.
* Is reasonably easy to read.
* Can be explained by two students.
* Demonstrates basic assembly programming concepts.

Be practical when making design decisions.
Do not introduce advanced abstractions just because they are technically impressive.
If there are multiple ways to implement something, prefer the simplest approach that is correct and compatible with the assignment.
When explaining assembly concepts, assume I understand general programming concepts but may need help remembering assembly syntax, registers, and system calls.
I want to be actively involved in understanding the implementation.

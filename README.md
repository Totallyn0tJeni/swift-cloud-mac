# Swift Cloud Mac

Write Swift on Windows. A real Mac in GitHub's cloud tests it, builds it for iPhone and Mac, opens it, uses it, and sends pictures back to your computer.

| iPhone | Mac |
|---|---|
| <img src="https://raw.githubusercontent.com/Totallyn0tJeni/swift-cloud-mac/results/FocusTimer/iphone-light.png" alt="Focus timer on iPhone" height="360"> | <img src="https://raw.githubusercontent.com/Totallyn0tJeni/swift-cloud-mac/results/FocusTimer/mac.png" alt="Focus timer on a Mac" height="360"> |

These are real pictures from the cloud Mac's newest run. See [every project's results](https://github.com/Totallyn0tJeni/swift-cloud-mac/tree/results).

## Start in your browser, with nothing to install

1. Open [Lesson 1](https://github.com/Totallyn0tJeni/swift-cloud-mac/edit/main/projects/LearnSwift/Core/01-Text.swift).
2. Read the notes and replace the answer line.
3. Click the green **Commit changes** button, then **Commit changes** again.
4. In about two minutes, refresh [your progress page](https://github.com/Totallyn0tJeni/swift-cloud-mac/blob/results/LearnSwift/README.md). It links to the next lesson.

This works for apps too. Change something in [the study timer](https://github.com/Totallyn0tJeni/swift-cloud-mac/edit/main/projects/FocusTimer/App/ContentView.swift), save it the same way, and the cloud Mac updates [its photos](https://github.com/Totallyn0tJeni/swift-cloud-mac/blob/results/FocusTimer/README.md) in a few minutes. While it works, watch the [Actions page](https://github.com/Totallyn0tJeni/swift-cloud-mac/actions).

## Set up your computer (once, optional)

Worth it when you want pictures to open by themselves, iPhone runs from one click, and one command for new projects.

1. Unzip this folder somewhere permanent, such as Documents.
2. Double-click `setup.cmd`. It installs Git, the GitHub command line and Visual Studio Code if you are missing any, signs you in to GitHub, and connects this folder to your repository.

## Every day

1. Open a file from your project, such as `projects/FocusTimer/App/ContentView.swift`.
2. Change something. Try swapping `.indigo` for `.pink`.
3. Press **Control + Shift + B**.

Your code is saved to GitHub, the Mac runs, and a page opens with your screenshots, or with the exact lines to fix. This shows the Mac version and takes about 3 minutes. Double-clicking `run.cmd` does the same.

**To run only the tests**, which takes about 1 minute, double-click `check.cmd`.

**To see it on an iPhone too**, which takes about 10 minutes, double-click `run-iphone.cmd`. In Visual Studio Code, use Terminal, Run Task, **Run on the cloud Mac and iPhone**.

## Have the Mac use your app

Each project has a `tour.txt`. The Mac follows it line by line, like a person would, and photographs your app as it goes:

```
tap Start
wait 3
see Pause
photo Counting down
```

| Line | What it does |
|---|---|
| `tap Start` | Presses the button named Start |
| `type Question: What is a struct?` | Types into the box named Question |
| `see Pause` | Checks that Pause is on the screen |
| `gone Pause` | Checks that it is not |
| `wait 3` | Waits 3 seconds |
| `photo Counting down` | Takes a picture with that caption |

If a step does not work, the run fails, names the line, and shows a picture of where it stopped. The iPhone run also records a film.

## Projects included

- **LearnSwift**: twelve short lessons that check your answers. Start here.
- **FocusTimer**: a study timer with breaks. Good for a first change.
- **FlashCards**: add cards and study them. Hard cards come back more often, and everything is saved. Shows lists, text boxes and saving.

## Start a new project

Double-click `new.cmd` and type a name. You get a small working app to change.

| Folder | What goes in it |
|---|---|
| `Core` | The rules of your app, with no screens |
| `App` | The screens, made with SwiftUI |
| `Tests` | Checks that the rules work |
| `Play` | A scratch pad for trying Swift |
| `tour.txt` | What the Mac should do in your app |

## Tap around in your app

To use the app yourself in your browser, run it on the iPhone once, then upload `results/YourProject/YourProject-iphone-simulator.zip` to [Appetize](https://appetize.io). It has a small free plan.

## Optional: run Swift on Windows too

This gives instant tests and better code completion for `Core`, `Tests` and `Play`. SwiftUI screens still need the cloud Mac. It is a large download. In a terminal:

```
winget install --id Microsoft.VisualStudio.2022.Community --exact --force --custom "--add Microsoft.VisualStudio.Component.Windows11SDK.22621 --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64" --source winget
winget install --id Swift.Toolchain -e --source winget
```

Then, in a new terminal: `cd projects/FocusTimer`, and `swift test` or `swift run Play`.

## Good to know

- **Keep the repository public.** The Mac is free for public repositories. In a private one it uses up your monthly allowance quickly.
- **Never put passwords or keys in this folder.** Everything in it is uploaded where anyone can read it.
- This does not put apps on a real iPhone or in the App Store. That needs Apple signing.

## Project ideas, easiest first

1. **Tip splitter**: text fields, sliders and simple maths.
2. **Habit tracker**: a list with check marks that saves. Borrow from FlashCards.
3. **Weather**: loading live information from the internet.

# Chapter 01 Windows Preview Build

The repository includes a Windows Desktop export preset for the opt-in Chapter 01 proposal preview.

## Automated build

The GitHub Actions workflow "Chapter 01 Windows Preview Build" exports a Windows x86_64 preview when relevant project files change in a pull request, or when manually dispatched.

The workflow temporarily changes the checked-out copy of project.godot to use:

res://scenes/chapter_01_proposal_preview.tscn

That edit exists only inside the CI runner. The committed project.godot continues to launch the production main scene.

## Artifact

The workflow uploads an artifact named Elyndra-Chapter01-Windows-Preview containing:
- Elyndra-Ch01-Preview.exe
- README.txt

The artifact is retained for 14 days. Download it from the successful workflow run's Artifacts section.

## Important

- This is a development preview, not a release candidate.
- It uses proposed story content, not approved canon.
- The preview writes only to its isolated Chapter 01 save files.
- The current environment and NPC art are greybox placeholders; final PixelLab assets are not included yet.
- A successful export proves packaging only. It does not replace visual testing on a Windows PC.

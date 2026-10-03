# Dogi — supplied artwork

Seven original transparent PNGs supplied by the product owner on 2026-10-02.
Do not replace them with generated imagery or screen-specific copies.

| Supplied image | Pose | Semantic states |
| --- | --- | --- |
| 1 | idle | idle |
| 2 | celebrate | celebrate |
| 3 | confused | recoverable error |
| 4 | searching | searching |
| 5 | sleeping | sleeping / empty |
| 6 | happy | happy / match found |
| 7 | curious | curious / thinking |

The owner approved short Flutter pose animations instead of a Rive rig. These
are transforms of supplied static artwork, not skeletal/facial animation.
There is no sound. Reduced motion uses static poses. Artwork is decorative;
localized UI text conveys the actual product state. Decode sizes are bounded
by the displayed size and pixel ratio; assets work without a network request.

Screens request `DogiMood`, not filenames or animation frames. `DogiCubit`
supports semantic state machines; the renderer owns motion. Future Rive assets
can replace the renderer without changing feature events or state semantics.

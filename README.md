# ID3A-Audio-Project
We recorded hand claps and balloon pops in Room 218 (Materials Science building) to capture the room's impulse response, convolved clean test sounds with it in MATLAB, and compared the result to real recordings of the same sounds played in the room.

How to run

1) Download or clone this repository and keep the folder structure as is.

2) In MATLAB, set the current folder to the repository folder (the one containing processReverb.m).
Run: processReverb

3) Modelled sounds and filter outputs are saved to output/ (created automatically).

What it does

Impulse responses: loads 3 claps and 3 balloon pops, checks that every file is 44.1 kHz, trims each to 5 ms before the peak and 1.25 s after, and normalizes to RMS 0.1.

Modelling: convolves each dry test sound (piano scale, speech, music) with each impulse response using audioHelper, giving 18 modelled sounds.

Comparison: plots the average spectrum of the 3 room recordings, the 3 clap models, the 3 balloon models, and the dry sound for each test sound.

Impulse plots: time-domain, visualHelper and dB spectra of Clap1 and Balloon1.

Other effects (step 19): applies response1 (low-pass) and response2 (high-pass) to all three test sounds.

## Files

note: The files in `wav/` are not the raw phone recordings. Before running `processReverb.m`, we prepared them by hand in the MATLAB console and in audio software, and those steps were not saved as scripts:

- Converted the phone recordings to 44.1 kHz WAV
- Trimmed each recording to remove silence before and after the sound
- Cut and roughly aligned the dry clips to match what was played in the room

| File | Type | Purpose |
|---|---|---|
| `processReverb.m` | Script | Main analysis script: run this |
| `audioHelper.m` | Function | Convolution using fftfilt (provided by the course) |
| `visualHelper.m` | Function | Frequency plots (provided by the course) |
| `response1.mat` | Data | Low-pass filter for step 19 (provided by the course) |
| `response2.mat` | Data | High-pass filter for step 19 (provided by the course) |
| `wav/clap1.wav`, `Clap2.wav`, `Clap3.wav` | Impulse | Hand-clap impulse recordings |
| `wav/balloon1.wav`, `Balloon2.wav`, `Balloon3.wav` | Impulse | Balloon-pop impulse recordings |
| `wav/Scale_audio_original.wav` | Dry sound | Clean piano scale |
| `wav/Test_voice_dry.wav` | Dry sound | Clean computer-generated speech |
| `wav/Music_dry.wav` | Dry sound | Clean classical music clip |
| `wav/Note1.wav` – `Note3.wav` | Room recording | Piano scale played in the room (3 takes) |
| `wav/Speech1.wav` – `Speech3.wav` | Room recording | Speech played in the room (3 takes) |
| `wav/Music1.wav` – `Music3.wav` | Room recording | Music played in the room (3 takes) |
| `wav/BackgroundNoise.wav` | Room recording | Empty room, background noise only |


Known limitations

Test sounds are about 5 s (speech about 1.5 s), shorter than the 10 s recommended.

The dry music clip only partly lines up with the music recordings, so the music comparison is approximate.

Recorded on a phone with automatic gain.

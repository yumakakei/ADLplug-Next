<!--
SPDX-FileCopyrightText: 2018-2019 Jean Pierre Cimalando
SPDX-FileCopyrightText: 2018 Olivier Humbert
SPDX-FileCopyrightText: 2019 Bruce Sutherland
SPDX-FileCopyrightText: 2026 Yuma Kakei <yumasansansan@gmail.com>
SPDX-License-Identifier: LAL-1.3 OR CC-BY-SA-4.0

This manual is ADLplug's user's guide (manual.txt, version 1.2), rewritten for ADLplug-Next and OPNplug-Next; what it says of the OPL3's algorithms, operators and polyphony, of arpeggiation and of volume models comes from there, and so do the pictures and sounds it shares with that guide. The SPDX lines name its copyright holders and its license, in the machine-readable form of the REUSE specification: at your choice, the Free Art License 1.3 or the Creative Commons Attribution-ShareAlike 4.0 International license (LICENSES/LAL-1.3.txt, LICENSES/CC-BY-SA-4.0.txt; see also docs/manual/LICENSE).
-->

# ADLplug-Next and OPNplug-Next User's Guide

English | [日本語](../ja/manual.md) | [Français (ADLplug 1.0)](http://jpcima.sdf1.org/software/documentation/ADLplug/manual/fr/manual.html)

ADLplug-Next and OPNplug-Next are FM synthesizer plugins that recreate two sound chips of Yamaha's: the OPL3 (YMF262) and the OPN2 (YM2612). This guide is for version 2.2. If something does not work as it says, please report it in the [issues](https://github.com/yumakakei/ADLplug-Next/issues) of the project.

- [Description](#description)
- [Installing](#installing)
- [Quick start](#quick-start)
- [The editor](#the-editor)
- [Banks and programs](#banks-and-programs)
- [Parts and volume](#parts-and-volume)
- [Algorithms](#algorithms)
- [Operators](#operators)
- [Tuning and other settings of a program](#tuning-and-other-settings-of-a-program)
- [Polyphony](#polyphony)
- [Emulator cores](#emulator-cores)
- [The chip's rate and the host's](#the-chips-rate-and-the-hosts)
- [Global settings](#global-settings)
- [MIDI](#midi)
- [Displays and the keyboard](#displays-and-the-keyboard)
- [What is saved, and where](#what-is-saved-and-where)
- [Parameters for the host](#parameters-for-the-host)
- [The standalone program](#the-standalone-program)
- [About](#about)

## Description

ADLplug-Next plays the OPL3, the FM chip of the Sound Blaster 16 and of many other sound cards of the 1990s. Its voices have two or four operators (the oscillators that FM synthesis combines), and one chip plays up to 18 voices at a time.

OPNplug-Next plays the OPN2, the FM chip of the Sega Mega Drive (Genesis), and the OPNA (YM2608), the chip of sound boards for NEC's PC-9801. Their voices have four operators, and one chip plays 6 voices at a time.

The chips are recreated in software (emulated) by [libADLMIDI](https://github.com/Wohlstand/libADLMIDI) and [libOPNMIDI](https://github.com/Wohlstand/libOPNMIDI), which also play them from MIDI as a General MIDI synthesizer would: each of the 16 MIDI channels plays an instrument of its own, and channel 10 plays percussion. One instance of a plugin can run many chips at once, for more voices than the real hardware ever had, and it comes with banks of instruments made for the games and other software of that time.

The plugins come as VST3, LV2, AU (macOS only), AAX and a standalone program.

## Installing

The builds are on the [Releases](https://github.com/yumakakei/ADLplug-Next/releases) page: installers for Windows and macOS, archives for Windows, macOS and Linux, and packages for Ubuntu and for RHEL, AlmaLinux and openSUSE. The installers put the plugins where hosts look for them, for every user of the computer, and delete the copies of them put in place by hand; the one for Windows also chooses between the builds for AVX-512 and for AVX2 by itself. Which archive or package suits your computer, and where each plugin goes, is in [Installing](https://github.com/yumakakei/ADLplug-Next#installing) in the README.

To remove what an installer installed, on Windows use Installed apps in Settings; on macOS delete the plugins and programs from the places it put them in (`/Library/Audio/Plug-Ins`, `/Library/Application Support/Avid/Audio/Plug-Ins` and `/Applications`), and the folder `/Library/Application Support/yumakakei/ADLplug-Next` with the licenses. Otherwise delete the folders you copied (such as `ADLplug-Next.vst3`), or remove the packages: `sudo apt remove adlplug-next opnplug-next` on Ubuntu, or `sudo dnf remove` or `sudo zypper remove` with the same names. The settings file stays behind (see [What is saved, and where](#what-is-saved-and-where)).

## Quick start

1. Add ADLplug-Next or OPNplug-Next to a track of your DAW, or of another host (a program that loads plugins), as an instrument, and play it from a MIDI keyboard or from the track. The keyboard at the bottom of its window plays too, with the mouse or the computer's keys.
2. Each MIDI channel plays the instrument that its program changes select, as in General MIDI, and channel 10 plays percussion. The bank loaded at first is "[AIL] The Fat Man 2op set, default AIL" in ADLplug-Next and "[WOPN] XG bank by Wohlstand" in OPNplug-Next.
3. To play another bank, click the folder button next to the bank's name and choose one under *Load from collection*.
4. In ADLplug-Next, the 4-operator instruments of a bank need channels kept for them: click the light bulb next to *4 ops*. Until then they make no sound (see [Polyphony](#polyphony)).

## The editor

![The editor of ADLplug-Next](../resources/adlplug-next.png)

![The editor of OPNplug-Next](../resources/opnplug-next.png)

The window of both plugins is 800 by 600 pixels, laid out alike:

- Along the top: the logo, which opens the *About* window; lights for the notes that each MIDI channel receives; the output level; and how much of the CPU the plugin takes.
- At the top left: the bank, and the program (instrument) of the part being edited, with buttons to load, save, rename and add them.
- *Part*, the part (MIDI channel) that the editor shows, with *Panic*; and *Volume*, the plugin's output volume.
- At the top right: the chips. The emulator core, the number of chips, and in ADLplug-Next the number of voices kept for 4 operators (*4 ops*), in OPNplug-Next the kind of chip (*Rate*).
- In the middle: the program's four operators, and at the right its algorithm, its tuning and, in OPNplug-Next, its *LFO Sensitivity*.
- Along the bottom: *Misc* and *Global*, a line that shows the value of a control, and a keyboard.

Holding the mouse over a knob, a slider or a waveform button shows its name and value in the line at the bottom left, for three seconds. Many controls also have a tooltip.

## Banks and programs

What the plugin plays is a set of **banks**. Each bank has a number, MSB:LSB, the two bytes of MIDI's bank select (shown as `000:000`), and a name, and holds **programs** (instruments): melodic ones, M000 to M127, which program changes choose, and percussion ones, P000 to P127, one for each key of a percussion channel. A bank file, `.wopl` for ADLplug-Next and `.wopn` for OPNplug-Next, holds such a set of banks, with a title of its own.

The field at the top left holds that title. *Save bank file...* proposes it as the name of the file, and *Bank information...* looks for it among the banks that come with the plugin.

The folder button opens a menu to load files, each of less than 8 MB:

- *Load bank file...* replaces every bank with those of a `.wopl` or `.wopn` file, and the title with the file's name. The global settings that the file holds replace the plugin's: *Volume model*, *Deep tremolo*, *Deep vibrato* and *MT-32* in ADLplug-Next, and the LFO and *Rate* in OPNplug-Next. A `.wopn` file has no volume model, so OPNplug-Next's goes back to *Generic*. Each part keeps the numbers of the bank and the program it had selected.
- *Load instrument file...* replaces the program selected with an instrument file: `.opli` or `.sbi` for ADLplug-Next, `.opni` for OPNplug-Next.
- *Load from collection* lists the banks that come with the plugin: 67 with ADLplug-Next, from the drivers and games of the 1990s (the part in brackets, such as `[AIL]`, names the driver or the format they come from), and 4 with OPNplug-Next.
- *Bank information...* shows where a bank of the collection came from (its file and the games that used it) and the notes that came with it. It is there while the title is the name of a bank of the collection, as it is after loading one.

The disk button opens a menu to save: *Save bank file...* writes every bank and the global settings into a `.wopl` or `.wopn` file, and *Save instrument file...* writes the program selected into an `.opli` or `.opni` file. The plugin asks before it writes over a file that is already there.

The list under the title selects the program of the part being edited. It has a submenu for each bank, such as `000:000 name`, which lists the melodic programs, or on part 10 the percussion programs. A program without a name of its own shows the General MIDI (or GS, XG) name of its number. The mouse wheel steps through the list.

The pencil button renames the bank and the program, up to 32 bytes each. The plus button opens a menu:

- *Add program* makes an empty program at the bank number (MSB:LSB) and the program number you give, melodic or percussive, if there is none there yet. Every value of the new program is the chip's 0, so set its envelope before you play it.
- *Delete program* deletes the program selected, *Delete bank* the melodic and the percussion bank of its number, and *Delete all banks* every bank. Each of them asks first.

What you change in the editor changes the program itself, in its bank: every part that has selected that program plays the change. The banks and the programs, with every change, are saved with the project. To use them in another project, save them in a bank file.

The plugin holds up to 64 banks, counting a melodic and a percussion bank of the same number as two; more are not taken.

## Parts and volume

The plugin is multitimbral: each of the 16 MIDI channels is a **part**, which plays the program it has selected, and all of them play at once. *Part* chooses which part the editor shows and edits, and which channel the keyboard at the bottom plays. It does not change the channel that the MIDI you send plays on.

A program change on a channel selects that program for its part, from the bank that the channel's last bank select (MSB and LSB) named, and the editor follows. Part 10 plays percussion: a program change on it selects a drum kit, the percussion bank `000:<the program number>`.

*Panic* stops every note at once.

*Volume* sets the output volume of the plugin, from -20 dB to +20 dB in steps of 1 dB, and silences it at the far left. A host sees it as the parameter *Master volume*, which it can automate.

## Algorithms

FM (frequency modulation) synthesis makes sound with oscillators called **operators**, connected to each other. The way they are connected is the **algorithm**. Each operator of an algorithm is a carrier or a modulator:

- a carrier makes the sound that you hear;
- a modulator changes the frequency of another operator, quickly. That operator is most often a carrier, but may be another modulator. Modulating an operator changes its spectrum, adding harmonics to it.

### ADLplug-Next (OPL3)

![The algorithm of ADLplug-Next](../resources/adlplug-next-algorithm.png)

The OPL3 has three kinds of algorithm:

- *2 op*: two operators;
- *4 op*: four operators;
- *2x2 op* (pseudo 4 operators): two voices of two operators, played together. The second voice can be tuned apart from the first.

Choose one of the three, and then how each pair is connected, *FM* or *AM*:

- with *2 op*, only the pair 1-2 counts, and operators 3 and 4 are greyed out;
- with *4 op*, both pairs count;
- with *2x2 op*, the pair 1-2 connects the first voice, and 3-4 the second.

The *?* button shows how the operators are connected for each choice:

![The algorithms of ADLplug-Next](../resources/adlplug-next-algorithms.png)

The diagrams read as follows: the blocks numbered 1 to 4 are the operators, each operator in the bottom row is a carrier, and every other operator is a modulator. The line that leaves operator 1 and comes back to it is its feedback.

*Feedback 1-2* sets how much of its own signal operator 1 feeds back into itself, from 0 to 7. *Feedback 3-4* sets the same for operator 3, the first of the second voice of a *2x2 op* program; in the other kinds it does nothing.

### OPNplug-Next (OPN2)

![The algorithm and the LFO sensitivity of OPNplug-Next](../resources/opnplug-next-algorithm.png)

The OPN2 has eight algorithms of four operators, chosen in the list under *Algorithm*. Each is written as a formula, in which `→` means "modulates" and `+` means "added to": `5 : (1→2)+(3→4)`, for example, is two pairs of a modulator and a carrier. The *?* button shows them as diagrams, which read as those of ADLplug-Next:

![The algorithms of OPNplug-Next](../resources/opnplug-next-algorithms.png)

*Feedback* sets how much of its own signal operator 1 feeds back into itself, from 0 to 7.

*LFO Sensitivity* sets how strongly the chip's LFO (low-frequency oscillator, see [Global settings](#global-settings)) moves the program: *AM*, from 0 to 3, its volume, in the operators whose *AM* button is on; *FM*, from 0 to 7, its pitch.

## Operators

### ADLplug-Next

![An operator of ADLplug-Next](../resources/adlplug-next-operator.png)

The four operators have the same controls, whether they are modulators or carriers.

The picture at the bottom left is the waveform of the operator's oscillator, and `<` and `>` step through the eight that the OPL3 has:

1. sine
2. half sine
3. absolute sine
4. pulse sine, also called quarter sine
5. alternating sine
6. camel sine, also called absolute alternating sine
7. square
8. logarithmic sawtooth, also called derived square

The knobs *A*, *D*, *S* and *R* make the envelope, which shapes the operator's volume over the course of a note:

![An ADSR envelope](../resources/adsr.svg)

- *A* (attack) and *D* (decay) set how long those stages last, from 0 to 15: the higher, the longer. At 15 the attack never ends, and the operator stays silent.
- *S* (sustain) sets the level that the decay falls to, held for as long as the key is down, from 0 to 15: the higher, the louder. When the *Sustain* flag is off, there is no such stage: the envelope goes on falling, at the rate of the release, and becomes an "ADR".
- *R* (release) sets how long the sound takes to die away once the key is released, from 0 to 15: the higher, the longer.

The flags:

- *Tremolo* and *Vibrato* add a slight, steady wobble to the volume and to the pitch (how much, *Deep tremolo* and *Deep vibrato* under [Global settings](#global-settings) decide).
- *Sustain* turns the sustain stage of the envelope on or off.
- *Key scaling* makes the envelope shorter as the notes get higher.

The sliders:

- *Lv* is the operator's level, from 0 to 63: the higher, the louder. Even at 0 an operator is not quite silent: it can still be heard faintly. A host can automate the level of each operator.
- *F\** is the frequency multiplier, from 0 to 15: the operator runs at the frequency of the note times this number, except that 0 is one half, 11 is 10, 13 is 12 and 14 is 15.
- *Ksl* (key scale level) makes the operator quieter as the notes get higher: not at all at the left, then by 1.5, 3 and 6 dB an octave. The line at the bottom left shows the chip's own value of it, in which 1 and 2 are the other way round (1 is 3 dB an octave, and 2 is 1.5).

### OPNplug-Next

![An operator of OPNplug-Next](../resources/opnplug-next-operator.png)

The four operators have the same controls. Their envelope knobs show the chip's own values, so they go the other way from ADLplug-Next's: the higher, the faster.

- *A* (attack), from 0 to 31: how fast the sound rises. At 0 it never rises, and the operator stays silent.
- The first *D* (first decay), from 0 to 31: how fast it falls from the top to the sustain level.
- The second *D* (second decay), from 0 to 31: how fast it goes on falling from there, while the key is down. At 0 it stays at the sustain level.
- *S* (sustain level), from 0 to 15: where the first decay gives way to the second. The higher, the lower the level.
- *R* (release), from 0 to 15: how fast the sound dies away once the key is released.

*AM* lets the LFO move the volume of the operator, as much as *AM* under *LFO Sensitivity* says.

The sliders:

- *Lv* is the operator's level, from 0 to 127: the higher, the louder. A host can automate the level of each operator.
- *F\** is the frequency multiplier, from 0 to 15: the operator runs at the frequency of the note times this number, except that 0 is one half.
- *Rsl* (rate scaling), from 0 to 3, makes the envelope faster as the notes get higher.

*Detune* moves the operator's frequency slightly up or down, by one of eight amounts. In the list, ε stands for the chip's smallest step, which grows with the pitch: `1 : ×1` and `5 : ×1` leave the frequency as it is, `2` to `4` raise it by one to three steps, and `6` to `8` lower it by one to three.

*SSG-EG* turns on the chip's repeating envelope, whose shape `<` and `>` choose among eight, as the picture shows: falling or rising, repeated or held at its end, and turning back or not.

## Tuning and other settings of a program

![The tuning of ADLplug-Next](../resources/adlplug-next-tuning.png) ![The tuning of OPNplug-Next](../resources/opnplug-next-tuning.png)

- *Note offset* shifts the notes of the program by whole semitones, from -127 to 127. In ADLplug-Next, *Note offset 1-2* shifts the program (the first voice, in a *2x2 op* program), and *Note offset 3-4* the second voice of a *2x2 op* program.
- *Fine tune 3-4* (ADLplug-Next) tunes the second voice of a *2x2 op* program apart from the first, by up to about 2 semitones up or down. The number is in semitones.
- *Percussion key* is the note that a percussion program sounds, whichever key plays it. At *C-1*, it sounds the key that plays it. The list names the notes as the keyboard does, with middle C (MIDI note 60) as C4. The items from *C-1 (128)* to *G9 (255)* are values that some banks hold; they sound as the notes 128 below them.
- *Velocity offset*, under *Misc*, from -127 to 127, is added to the velocity of every note the program plays, and the sum is held between 1 and 127.

## Polyphony

![The chips of ADLplug-Next](../resources/adlplug-next-chips.png) ![The chips of OPNplug-Next](../resources/opnplug-next-chips.png)

*Chips* sets how many chips the plugin runs, from 1 to 100. It takes effect half a second after it was last changed, and so does *4 ops*.

### ADLplug-Next

A program plays on the 18 general channels of an OPL3, and a voice of *2 op* takes one of them: a chip plays 18 such voices.

- A voice of *2x2 op* takes two channels, chosen as for *2 op*: a chip plays half as many, 9.
- A voice of *4 op* takes two channels as well, but not any two: they have to be kept for 4 operators. A chip can keep up to 12 channels so, for 6 voices.

![The channels kept for 4 operators](../resources/voices4op.png)

The picture shows two chips of 18 channels. 16 of their channels are kept for 8 voices of 4 operators, each voice on two channels, one pink and one blue. The other 20 channels, in grey, play 20 voices of *2 op*, or 10 of *2x2 op*.

*4 ops* sets how many voices of 4 operators the plugin keeps channels for, up to 6 for each chip.

**Warning:** with *4 ops* at 0, the programs of 4 operators make no sound. It is 0 at first, and loading a bank does not change it.

The light bulb stops every note and sets *4 ops* for the banks loaded: none if they have no program of 4 operators, 2 for each chip if only their percussion has some, 6 for each chip if 7 in 8 of their melodic programs are of 4 operators, and 4 otherwise. It also turns the chip's rhythm mode on or off, as their percussion programs need it. The value is a suggestion, and may not be the best one.

### OPNplug-Next

An OPN2 has 6 channels, each of which plays one voice of 4 operators.

*Rate* sets the clock and the rate that the chip runs at: those of the OPN2 (*OPN2 53 kHz*, 53267 samples a second) or those of the OPNA (*OPNA 55 kHz*, 55466). A bank file says which its instruments were made for, and loading it sets *Rate*.

### Arpeggiation

When every channel is busy and a new note has none to take, the plugin shares a channel between two or more voices, switching it from one to the other quickly. This arpeggiation gives an illusion of polyphony, but also an audible distortion, which can be unpleasant.

- [A chord on the "Harpsichord" instrument, without arpeggiation](../resources/arpeggio-no.opus)
- [The same chord, with arpeggiation](../resources/arpeggio-yes.opus)

Arpeggiation means that there are not enough voices: add chips, or in ADLplug-Next voices of 4 operators.

### How a channel is taken for a new note

*Channel allocation*, a submenu of the emulator menu, chooses which channel a new note takes, and so which note gives way when every channel is busy:

- *Automatic*, the default: the library chooses. In ADLplug-Next it goes by the *Volume model*: *Any released* for *HMI* and *HMI (old)*, *Same instrument* for *MS AdLib* and *IMF Creator*, and *Off-delay* for the others. In OPNplug-Next it is always *Off-delay*.
- *Off-delay*: only a channel whose sound has had time to end.
- *Same instrument*: first a released channel that played the same instrument.
- *Any released*: the first channel whose note was released.

## Emulator cores

An emulator core is a program that recreates a sound chip in software. For the same chip, the cores differ in how faithfully they sound and in how much of the CPU they take.

The button next to *Core* shows the core in use, whose name its tooltip gives. A click on it opens the emulator menu: every core of the plugin, the default first, then *Channel allocation* and *Resampling...*. While the plugin changes its core, its number of chips, its *4 ops* or its *Channel allocation*, it is silent for a moment, and MIDI that comes from the host meanwhile is not played.

*Speed* below is how many times faster than real time a core played nine notes on one chip at 44.1 kHz, on an Intel Core i7-1360P: at 100×, one second of sound takes 0.01 seconds to make. An instance runs two chips at first. With *full panning*, a sound can sit anywhere between left and right; without it, only on the left, in the centre or on the right. The OPL2 is mono.

**ADLplug-Next**

| Core                             | Chip           | Notes                                                                                             | Speed | Full panning |
|----------------------------------|----------------|---------------------------------------------------------------------------------------------------|------:|--------------|
| DOSBox 0.74-r4111 OPL3 (default) | OPL3 (YMF262)  | Accurate and fast, per libADLMIDI                                                                 |  346× | yes          |
| Nuked OPL3 (v 1.8)               | OPL3 (YMF262)  | Very accurate, and needs more CPU power, per libADLMIDI                                           |   57× | yes          |
| Nuked OPL3 Fast (by tgies)       | OPL3 (YMF262)  | A faster derivative (fork) of Nuked OPL3 with bit-identical output; replaces Nuked OPL3 1.7.4     |   73× | yes          |
| YMFM OPL3                        | OPL3 (YMF262)  | Aims to be indistinguishable by ear rather than exact to the bit, at a reasonable speed, per ymfm |  101× | no           |
| Opal OPL3                        | OPL3 (YMF262)  | Inaccurate, per libADLMIDI; written for Reality Adlib Tracker tunes, and has no percussion mode   |  109× | yes          |
| Java 1.0.6 OPL3                  | OPL3 (YMF262)  | Partly accurate, per libADLMIDI                                                                   |   76× | yes          |
| YMF262-LLE OPL3                  | OPL3 (YMF262)  | Low-level; too heavy for ordinary CPUs, per libADLMIDI                                            |  1.7× | no           |
| ADLplug-Next OPL3                | OPL3 (YMF262)  | ADLplug-Next's own: the same output as YMF262-LLE, sample for sample, fast enough for real time   |  176× | yes          |
| DOSBox 0.74-r4111 OPL2           | OPL2 (YM3812)  | DOSBox's core run as an OPL2                                                                      |  515× | mono         |
| MAME OPL2                        | OPL2 (YM3812)  | MAME's YM3812 core                                                                                |  214× | mono         |
| YMFM OPL2                        | OPL2 (YM3812)  | As YMFM OPL3                                                                                      |  184× | mono         |
| Nuked OPL2 Lite                  | OPL2 (YM3812)  | By Nuke.YKT, version 0.9 beta                                                                     |   88× | mono         |
| YM3812-LLE OPL2                  | OPL2 (YM3812)  | As YMF262-LLE                                                                                     |  3.5× | mono         |
| ESFMu                            | ESFM (ESS)     | ESS's extended OPL3 clone, emulated on the basis of Nuked OPL3; libADLMIDI plays it as an OPL3    |  9.7× | yes          |
| Nuked CQM                        | CQM (Creative) | Creative's OPL3 clone chip, by Nuke.YKT, version 0.9 beta                                         |   22× | no           |

**OPNplug-Next**

| Core                     | Chip           | Notes                                                                                                        | Speed | Full panning |
|--------------------------|----------------|--------------------------------------------------------------------------------------------------------------|------:|--------------|
| MAME YM2612 (default)    | OPN2 (YM2612)  | Accurate, and fast even on slow devices, per libOPNMIDI                                                      |  247× | yes          |
| Nuked OPN2 (2612)        | OPN2 (YM2612)  | Very accurate, and needs a very powerful CPU, per libOPNMIDI                                                 |   21× | yes          |
| Nuked OPN2 (3438)        | OPN2C (YM3438) | The same core as a YM3438                                                                                    |   21× | yes          |
| GENS/GS II OPN2          | OPN2 (YM2612)  | The fastest, but very outdated and inaccurate, per libOPNMIDI                                                |  321× | yes          |
| YMFM OPN2                | OPN2 (YM2612)  | As YMFM OPL3                                                                                                 |  107× | yes          |
| YM2612-LLE OPN2          | OPN2 (YM2612)  | Low-level; very accurate, and so heavy that slow machines can only render with it, per libOPNMIDI            |  1.4× | no           |
| YM3438-LLE OPN2          | OPN2C (YM3438) | As YM2612-LLE                                                                                                |  2.3× | no           |
| YMF276-LLE OPN2          | OPN2L (YMF276) | As YM2612-LLE                                                                                                |  2.0× | no           |
| MAME YM2608              | OPNA (YM2608)  | Accurate, and fast even on slow devices, per libOPNMIDI                                                      |  175× | yes          |
| Neko Project II Kai OPNA | OPNA (YM2608)  | Partly accurate, and fast on slow devices, per libOPNMIDI; its SSG-EG is an experimental libOPNMIDI addition |  325× | yes          |
| YMFM OPNA                | OPNA (YM2608)  | As YMFM OPL3                                                                                                 |   66× | no           |
| YM2608-LLE OPNA          | OPNA (YM2608)  | As YM2612-LLE                                                                                                |  0.3× | no           |

In the builds for x86-64, ADLplug-Next OPL3 does most of its work in a version written in assembly, for AVX-512 on a CPU that has it and for AVX2 on the others; its speed above is that of the version for AVX2.

The low-level (LLE) cores recreate a chip's circuits as read from photos of its inside (die shots). They are the most faithful, and so heavy that most computers cannot play them in real time: use them when you render (write the sound to a file) in a DAW.

A build of the plugins can leave cores out, and the builds of this project's Releases page have all of them. A core that a build leaves out is not in its menu. A project that chose such a core plays with another core of the same chip, where the build has one (*DOSBox 0.74-r4111 OPL2* for an OPL2 core, *MAME YM2608* for an OPNA core), and otherwise with the default core. The project keeps the core it chose, for a build that has it.

## The chip's rate and the host's

A sound chip runs at a rate of its own: 49716 samples a second for the OPL3, 53267 for the OPN2, 55466 for the OPNA. A host asks for its own rate, usually 44100 or 48000, so something has to convert between the two.

Where the two rates share a factor, the plugin takes the chip's own samples and converts them with a filter made for that pair of rates. Nothing of the top octave is lost, and nothing folds back into what you hear. That is the case for the OPL3 at the rates that hosts ask for.

Where they share none, that kind of filter would need millions of numbers to hold it (53267 is a prime number, so no host rate shares a factor with it), and the conversion is left to the straight-line interpolation inside libADLMIDI and libOPNMIDI, as it was before. That is the case for the OPN2 and the OPNA with the default settings.

*Resampling...* in the emulator menu opens the settings of the conversion:

![The Resampling window](../resources/resampling.png)

- *Where*: the plugin's own filter (the default), or the libraries' straight line as before.
- *Setting*: *fast*, *good* (the default), *best* or *extreme*. A named setting fills in the fields below it, and becomes *By hand* when you change one of them. The named settings are places to start from: they differ in *Attenuation* (96, 120, 144 and 180 dB) and in *Bandwidth* (0.91, 0.95, 0.98 and 0.99).
- *Method*, *Window* and *Phase*: how the filter is made, with a window (*window*, the default), by Parks-McClellan (*remez*) or by refining the window's design (*refine*); with which window; and with a linear phase (the default) or a minimum phase, which has no pre-ringing but adds a delay, which the plugin reports to the host.
- The fields: how far down the stopband has to be (*Attenuation*), how far the passband may stray from flat (*Passband ripple*, where 0 lets the design decide), the part of the band that is kept (*Bandwidth*), and how long the filter may be (*Max taps*, among others). Each field's tooltip says what it does.

Nothing changes until you click *Apply*, since every change makes a new filter, which takes a moment. The notes that sound then are cut. The line above the buttons says what became of the last settings applied: the filter running, with how many multiplications it takes for each sample and how much memory it holds, or why it could not be made, in which case the libraries' interpolation plays in its place. The plugin caps none of the figures: raising *Max taps* gives the OPN2 and the OPNA a filter too, at the cost of tens of megabytes of memory.

The settings are saved with the project. They are not parameters that a host can automate.

## Global settings

![The global settings of ADLplug-Next](../resources/adlplug-next-global.png) ![The global settings of OPNplug-Next](../resources/opnplug-next-global.png)

The settings under *Global* belong to the whole plugin, and a bank file holds them, but for OPNplug-Next's *Volume model*.

*Volume model* sets how the plugin turns the volumes of MIDI (velocity, channel volume, expression) and the operators' levels into the chip's levels. Most of the models are the formulas of the drivers that games of the time played their music with. *Generic* suits most banks, but a bank taken from a game sounds as it did in the game with the model of its driver: *DMX* for Doom, *Apogee* for Duke Nukem 3D, for example. Loading a bank file sets the model it holds.

- ADLplug-Next has *Generic*, *Native* (the OPL3's own logarithmic scale), *DMX*, *Apogee*, *Win9x* (the driver of the Sound Blaster 16 for Windows 9x), *DMX (fixed AM)*, *Apogee (fixed AM)*, *AIL*, *Win9x (generic FM)*, *HMI*, *HMI (old)*, *MS AdLib* (the AdLib driver of Windows 3.1), *IMF Creator* and *O'Connell FM Synth*.
- OPNplug-Next has *Generic*, *Native* (the OPN2's own logarithmic scale), *DMX*, *Apogee* and *Win9x*.

In ADLplug-Next:

- *Deep tremolo* and *Deep vibrato* make the *Tremolo* and the *Vibrato* of the operators deeper. The depths are fixed in the YMF262: the tremolo moves the volume by 1.0 dB, or 4.8 dB when deep, and the vibrato moves the pitch by 7 cents (hundredths of a semitone), or 14 cents when deep.
- *MT-32* gives the MIDI channels the defaults of Roland's MT-32: a volume of 127 rather than 100, and a pitch bend range of 12 semitones rather than 2. Turning it on or off sets every channel to those defaults at once.

In OPNplug-Next, *LFO enabled* turns the chip's LFO on, and the list next to it sets its frequency: 3.98, 5.56, 6.02, 6.37, 6.88, 9.63, 48.1 or 72.2 Hz. How much the LFO moves a program is set by its *LFO Sensitivity* and its operators' *AM*.

## MIDI

The plugin plays all 16 MIDI channels, each a part with the program it has selected (see [Parts and volume](#parts-and-volume)). Channel 10 plays percussion. The libraries make other channels play percussion as well when the music asks them to, with bank select MSB 126 or 127 (but in GS mode) or with GS's message that makes a part a rhythm part; the editor still shows those parts as melodic.

A note-on with a velocity of 0 is a note-off. When a bank number has no program at the number asked for, the program of the same number in bank MSB:0 plays, and failing that, the one in bank 0:0.

The libraries respond to these System Exclusive messages (the MIDI messages meant for a particular kind of device):

- GM System On, which resets the synthesizer in GM mode, and GM System Off, which resets it in XG mode;
- Roland GS Reset and GS's System Mode Set, which reset it in GS mode, and GS's *use for rhythm part*;
- Yamaha XG System On, which resets it in XG mode;
- Master Volume, which sets a volume of the libraries' own, apart from the plugin's *Volume*.

A reset sets every channel's controllers back (volume, pan, pitch bend, RPN), stops every note and sets the master volume back; the programs and banks that the channels selected stay as they were.

The controllers they respond to:

| Controller                 | Number      |
|----------------------------|-------------|
| Bank select (MSB, LSB)     | 0, 32       |
| Modulation (vibrato)       | 1           |
| Portamento time, switch    | 5, 37, 65   |
| Data entry (MSB, LSB)      | 6, 38       |
| Volume                     | 7           |
| Pan                        | 10          |
| Expression                 | 11          |
| Sustain pedal              | 64          |
| Sostenuto pedal            | 66          |
| Soft pedal (velocity ×0.8) | 67          |
| Brightness                 | 74          |
| NRPN, RPN                  | 98-101      |
| All sound off              | 120         |
| Reset all controllers      | 121         |
| All notes off              | 123         |

The pitch bend range is 2 semitones (12 with *MT-32* in ADLplug-Next), and RPN 0 changes it. Under XG, the NRPNs of vibrato rate, depth and delay (1:8, 1:9 and 1:10) work too. Polyphonic aftertouch adds vibrato to its note, and channel aftertouch to its channel.

## Displays and the keyboard

- The line at the bottom left shows *OPL Ready* or *OPN Ready*, and the name and value of a knob, a slider or a waveform button that the mouse is over or moves, for three seconds.
- *CPU* shows, twice a second, how long the plugin took to make the last block of sound, as a share of how long that block plays. It can go over 100%.
- The 2 by 8 lights at the top are the MIDI channels, 1 to 8 above and 9 to 16 below. A light is on while its channel has a note that was turned on and not yet off.
- The two bars next to them are the level of the output, left above and right below.
- The keyboard shows in grey the notes held on the channel of the part being edited, and with a red dot the key of the percussion program selected.

The keyboard plays the part being edited. A click plays a note, louder the further down the key it is. The computer's keys play too: the button at the right of the keyboard chooses their layout (*Use QWERTY keys*, *Use QWERTZ keys* or *Use AZERTY keys*), and *+* and *-* move them by octaves. On a QWERTY keyboard, `z` plays C5 at first, an octave above middle C.

## What is saved, and where

A project saves, for each instance of the plugin:

- the banks and the programs, with every change made to them, and the title;
- the program that each part has selected;
- the core, the number of chips, *4 ops*, *Rate* and *Channel allocation*;
- the global settings and the settings of the conversion (*Resampling...*);
- the part that the editor shows, and *Volume*.

The octave of the computer's keys, and what System Exclusive messages changed in the libraries (their mode, their master volume, the channels' controllers), are not saved.

A bank file (`.wopl`, `.wopn`) holds the banks, their programs and names, and the global settings (in ADLplug-Next *Volume model*, *Deep tremolo*, *Deep vibrato* and *MT-32*; in OPNplug-Next the LFO and *Rate*). It does not hold the core, the number of chips, *4 ops* or *Channel allocation*.

Each plugin also has a settings file, one for all its instances, with the last folder that a bank or an instrument was loaded from or saved into, and the layout of the computer's keys (with the key maps, which can be edited in the file):

- Windows: `%APPDATA%\yumakakei\ADLplug-Next.ini`
- macOS: `~/Library/Application Support/yumakakei/ADLplug-Next.ini`
- Linux: `~/.config/yumakakei/ADLplug-Next.ini` (under `$XDG_CONFIG_HOME` if it is set)

OPNplug-Next's is `OPNplug-Next.ini` in the same place. When there is none yet, the plugin reads the settings of ADLplug or OPNplug, and saves its own. On Linux, `/etc/ADLplug-Next/ADLplug-Next.ini` can hold defaults for every user. How projects made with ADLplug and OPNplug open is in [Coming from ADLplug](https://github.com/yumakakei/ADLplug-Next#coming-from-adlplug) in the README.

## Parameters for the host

A host sees these parameters of the plugin, and can automate the first two:

- *Master volume* (*Volume*);
- the *Level* of each operator of each part, as *[Part 1] Carrier 1 Level* and so on in ADLplug-Next (*Modulator 1*, *Carrier 1*, *Modulator 2* and *Carrier 2* are operators 1 to 4 of the editor), and as *[Part 1] Operator 1 Level* and so on in OPNplug-Next;
- *Emulator*, *Chip count*, *4op channel count* (ADLplug-Next) or *Chip type* (*Rate*, OPNplug-Next), *Volume model*, *Deep tremolo*, *Deep vibrato* and *MT-32 defaults* (ADLplug-Next) or *LFO enable* and *LFO frequency* (OPNplug-Next), and *Channel allocation*.

Automating an operator's level changes the program that its part has selected, as changing it in the editor does.

## The standalone program

The standalone program plays the plugin without a host. *Options* at the top left of its window opens a menu: *Audio/MIDI Settings...* chooses the audio and MIDI devices (ASIO among them on Windows), *Save current state...* and *Load a saved state...* save and load what a project would save, and *Reset to default state* starts again.

## About

A click on the logo opens the *About* window. It shows the version, and under it *Development version* or *Release*: a version with an odd number in the middle or at the end, such as 2.1.40+20261130.0546.git60fd613, is a development version, and a release has even numbers, such as 2.2.0. It also has a link to the project's home page, and names those it thanks: the authors of libADLMIDI and libOPNMIDI, of the original ADLMIDI software, and of the emulator cores.

ADLplug-Next and OPNplug-Next are developed by Yuma Kakei, from ADLplug and OPNplug by Jean Pierre Cimalando, who developed ADLplug in 2018. ADLplug was made so that the OPL3's FM could be used to compose, and to bring the making of chiptunes to as many musicians as possible. Its guide, which this one comes from, also thanked:

- for instrument design: Sneakernets, Papiezak, Vitaly Novichkov;
- artists: Brian (linuxsynths.com), Garvalf;
- for translation: Olivier Humbert, Bruce Sutherland;
- for artwork: Christopher Arndt.

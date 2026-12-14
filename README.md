# FPGA Digital Piano (Sa Re Ga Ma Pa Dha Ni)

A 7-note digital piano implemented in Verilog on the **Xilinx Artix-7 XC7A100T-CSG324-1** FPGA. Pre-recorded notes are stored in on-chip Block RAM (BRAM) as 16-bit samples at 8 kHz and played back through a PWM audio output on the board's audio jack. Switches select the note, and LEDs plus the 7-segment display show which note is active.

> Verified in simulation, synthesis, implementation and bitstream generation, and tested on hardware.
 
---   

## Features

- 7 notes (Sa, Re, Ga, Ma, Pa, Dha, Ni) stored in BRAM, 16-bit signed samples
- 8 kHz sampling rate, chosen from a MATLAB spectrum analysis of the recordings
- Exact 8 kHz sample tick from the 100 MHz system clock (divide by 12,500)
- Priority-based note selection from 7 switches
- One-shot playback: each note plays once from start to end, then re-arms when the switch is released
- 10-bit PWM audio output (about 97.66 kHz carrier) to the on-board audio amplifier
- LED and 7-segment indication of the selected note
- Python tool for converting `.wav` recordings to `.mem` files
- MATLAB script for frequency-spectrum and 99% energy bandwidth analysis

## Hardware

| Item | Detail |
|---|---|
| FPGA | Xilinx Artix-7 XC7A100T-CSG324-1 |
| Board | Digilent Nexys A7-100T (pin map in `constraints/`) |
| Clock | 100 MHz (pin E3) |
| Audio | PWM on pin A11, amplifier enable on D12 |
| Tools | Vivado (synthesis, implementation, bitstream), MATLAB, Python 3 (NumPy, SciPy) |

## System Architecture

```
                +-------------------------------------------------------+
 100 MHz clk -->| Clock divider (/12500) --> audio_tick (8 kHz)         |
                +-------------------------------------------------------+
                                        |
 SW[6:0] --> Priority encoder --> note_selector --> Playback control ---+
                  |                                  (per-note address  |
                  |                                   counters + done)  |
                  v                                         |           |
        outputencoder (LEDs, 7-seg)                         v           |
                                              +-------------------------+
                                              | 7 x audio_rom (BRAM)    |
                                              | sa re ga ma pa dh ni    |
                                              +-------------------------+
                                                            |
                                    16-bit signed sample -> unsigned (flip MSB)
                                                            |
                                           10-bit PWM (top 10 bits of sample)
                                                            |
                                              audio_out --> audio jack
```

### How it works

1. **Sample clock.** A 14-bit counter divides the 100 MHz clock by 12,500 and generates `audio_tick` at 8 kHz (one sample every 125 us).
2. **Note selection.** `key_in[6:0]` goes through a priority encoder (`casez`). If several switches are on, the highest-numbered one wins (Ni has the highest priority). Sa plays only when SW0 is the only switch on. No switch selects silence.
3. **Playback.** Each note has its own address counter and `done` flag. While a note is selected, its address advances on every `audio_tick`. At the last sample the note is marked done and the output goes silent until all switches are released, which re-arms all notes.
4. **Memory.** Each note is a `audio_rom` instance that loads its `.mem` file with `$readmemh` and has a synchronous read, so Vivado infers Block RAM.
5. **Audio output.** The signed 16-bit sample is converted to unsigned by inverting the MSB. A free-running 10-bit counter is compared with the top 10 bits of the sample to produce the PWM signal. The board's output filter turns this into analog audio.
6. **Indication.** `outputencoder` drives the 8 LEDs (one-hot, LED0 = idle, LED1 = Sa ... LED7 = Ni) and the 7-segment display (digit 0 only).

## Sampling-Rate Analysis

MATLAB FFT analysis (`scripts/analyze_spectrum.m`) of the recorded notes showed that about **99% of the signal energy lies below about 2.5 kHz**. Taking 3 kHz as the maximum frequency gives a minimum sampling rate of 6 kHz. To leave a safety margin, the design uses **fs = 8 kHz**, which gives a Nyquist limit of 4 kHz, well above the signal content.

## Memory Usage

| Note | Samples | Duration @ 8 kHz | Data (16-bit) |
|---|---|---|---|
| Sa | 35,157 | 4.39 s | 562,512 bits |
| Re | 35,157 | 4.39 s | 562,512 bits |
| Ga | 12,000 | 1.50 s | 192,000 bits |
| Ma | 12,000 | 1.50 s | 192,000 bits |
| Pa | 12,000 | 1.50 s | 192,000 bits |
| Dha | 12,000 | 1.50 s | 192,000 bits |
| Ni | 12,000 | 1.50 s | 192,000 bits |
| **Total** | **130,314** | **16.29 s** | **2,085,024 bits (about 2.09 Mbit)** |

The XC7A100T has 135 RAMB36 blocks (4,976,640 bits in total). After implementation, Vivado reports **55 of 135 BRAM (40.74%)** used, so **all 7 notes fit with no truncation and no overflow**, and about 59% of the BRAM is still free.

## Repository Structure

```
.
├── README.md
├── .gitignore
├── src/
│   ├── digital_instrument.v     # Top module: divider, selector, playback, PWM
│   ├── audio_rom.v              # Parameterized BRAM-based ROM
│   └── outputencoder.v          # LED and 7-segment driver
├── sim/
│   └── tb_dsphproject.v         # Testbench
├── constraints/
│   └── nexys_a7_100t.xdc        # Pin and clock constraints
├── mem/                         # sa.mem re.mem ga.mem ma.mem pa.mem dh.mem ni.mem
├── audio/                       # Original .wav recordings
├── scripts/
│   ├── wav_to_mem.py            # WAV -> 8 kHz 16-bit .mem converter
│   └── analyze_spectrum.m       # MATLAB FFT / 99% energy analysis
├── bitstream/
│   └── digital_instrument.bit
└── docs/                        # Reports, Vivado reports, waveforms, photos
```

## Controls

| Switch | Note | LED shown |
|---|---|---|
| none | Silence | LED0 |
| SW0 | Sa | LED1 |
| SW1 | Re | LED2 |
| SW2 | Ga | LED3 |
| SW3 | Ma | LED4 |
| SW4 | Pa | LED5 |
| SW5 | Dha | LED6 |
| SW6 | Ni | LED7 |

- Reset: centre push button (BTNC, pin N17), active high.
- Plug headphones or speakers into the audio jack.
- Turn a switch off and back on to replay a note.

## Pin Mapping (summary)

| Signal | Pin | Signal | Pin |
|---|---|---|---|
| clk | E3 | audio_out | A11 |
| rst | N17 | audio_en | D12 |
| key_in[0..6] | J15, L16, M13, R15, R17, T18, U18 | led[0..7] | H17, K15, J13, N14, R18, V17, U17, U16 |

The full list, including the 7-segment pins, is in `constraints/nexys_a7_100t.xdc`.

## How to Run

### 1. Generate the memory files

```bash
pip install numpy scipy
cd scripts
python wav_to_mem.py
```

The script resamples each `.wav` to 8 kHz, removes the DC offset, normalizes to full scale (+/-32767), and writes one 4-digit hexadecimal 16-bit sample per line. Copy the resulting `.mem` files to `mem/` (and add them to the Vivado project).

### 2. Simulate

1. Create a Vivado project for part `xc7a100tcsg324-1`.
2. Add `src/*.v` as design sources, `sim/tb_dsphproject.v` as a simulation source, and all `mem/*.mem` files.
3. Run Behavioral Simulation with `tb_dsphproject` as top.

### 3. Build and program

1. Add `constraints/nexys_a7_100t.xdc` as constraints.
2. Set `digital_instrument` as top, then run Synthesis, Implementation and Generate Bitstream.
3. Open Hardware Manager and program the board, or load `bitstream/digital_instrument.bit` directly.

## Results

Post-implementation results from Vivado for the XC7A100T-CSG324-1 at a 100 MHz clock (10 ns period).

| Metric | Value |
|---|---|
| Sampling rate | 8 kHz |
| Stored sample resolution | 16-bit |
| PWM resolution / carrier | 10-bit / about 97.66 kHz |
| LUT | 354 of 63,400 (0.56%) |
| Flip-flops | 169 of 126,800 (0.13%) |
| BRAM | 55 of 135 (40.74%) |
| IO | 34 of 210 (16.19%) |
| BUFG | 1 of 32 (3.13%) |
| Worst setup slack (WNS) | +2.453 ns, 0 failing endpoints |
| Worst hold slack (WHS) | +0.184 ns, 0 failing endpoints |
| Worst pulse width slack (WPWS) | +4.5 ns, 0 failing endpoints |
| Total on-chip power | 0.205 W (dynamic 0.105 W, static 0.100 W) |
| BRAM power | 0.090 W (85% of dynamic power) |
| Junction temperature | 25.9 C |
| DRC | 22 warnings, 0 errors |
| Hardware test | Passed, all 7 notes play correctly on the FPGA |

Timing is fully met (all slacks positive, 1,141 setup/hold endpoints). The design uses very little logic, and most of the power goes to the BRAM that holds the audio. Power confidence in the Vivado report is "Low" because no switching-activity file was used.

## Limitations and Future Work

- The stored samples are 16-bit, but the PWM output uses the top 10 bits, so output resolution is 10 bits.
- Notes are one-shot and monophonic (only one note at a time).
- Switch inputs are not synchronized to the clock or debounced.
- Possible extensions: polyphonic mixing, I2S/DAC output, ADSR envelope, more octaves, MIDI input.
- it can be made using addition of different sinusoidal wave rather than storing pre recorded data.

## Author

**Tirth Andhariya**
Course: Digital Signal Processing Hardware, Dhirubhai Ambani University
GitHub: [@tirth24102006](https://github.com/tirth24102006)

## Documentation

The full project documentation is in the `docs/` folder:
- **Code Report (PDF):** every source file explained block by block.
- **Project Report (PDF):** analysis, design decisions, results and conclusions.

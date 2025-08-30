# ECE-745-All-Porjects_RTL_Design_and_Simulation_of_an_I2C_Multi-Bus-Master
This project implements a configurable I²C Multi-Bus (IICMB) Master controller in VHDL, designed for integration into SoCs using Avalon-MM and Wishbone bus interfaces. The controller manages multiple I²C buses, supporting communication with standard I²C devices while ensuring proper arbitration, sequencing, and bus state handling.

Features
  Multi-Bus Support: Controls multiple I²C buses simultaneously.
  Bus Interfaces: Provides both Avalon-MM and Wishbone interfaces for flexible SoC integration.
  RTL Modules: Includes bus state machine, sequencer, signal conditioners, and register blocks.
  Simulation Environment: ModelSim setup with Makefile, modelsim.ini, and waveform configuration (wave.do).
  Documentation: Includes design reference (iicmb_mb.pdf).

Project Structure
  rtl/ – VHDL source files (controller logic, bus interfaces, state machines).
  sim/ – Simulation setup (ModelSim configs, Makefile, waveforms).
  docs/ – Project documentation.

Key Learnings
  Designed a synthesizable RTL I²C controller with multi-bus capability.
  Implemented bus protocols (Avalon & Wishbone) for SoC integration.
  Built and verified hardware behavior using testbenches and ModelSim simulation.

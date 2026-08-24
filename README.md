\# DDR5 Memory Controller — SystemVerilog RTL + UVM



A proof-of-concept DDR5 memory controller implemented in SystemVerilog, with a modular RTL architecture and UVM-based verification environment.



\## Project Overview



The controller is organized into independent RTL blocks for:



\- Address mapping

\- Command handling

\- Bank management

\- Burst handling

\- Read/write control

\- Refresh management

\- Timing management

\- Request arbitration

\- Command scheduling



\## RTL Architecture



```text

&#x20;                   DDR5 Controller

&#x20;                         |

&#x20;       +-----------------+-----------------+

&#x20;       |        |        |        |        |

&#x20;    Address  Command   Bank    Timing   Refresh

&#x20;     Map               Manager

&#x20;       |        |        |        |

&#x20;       +--------+--------+--------+

&#x20;                         |

&#x20;                 Scheduler / Arbiter

&#x20;                         |

&#x20;                   Read / Write

&#x20;                         |

&#x20;                      Burst

Verification Environment



The project includes a UVM verification architecture containing:



ddr5\_transaction

ddr5\_sequencer

ddr5\_sequence

ddr5\_driver

ddr5\_monitor

ddr5\_scoreboard

ddr5\_coverage

ddr5\_agent

ddr5\_env

ddr5\_test



The UVM components are organized around ddr5\_pkg.sv.



Tools

SystemVerilog

Questa Altera Starter FPGA Edition

UVM 1.1d

Quartus/Altera FPGA toolchain

Compilation

RTL



From the uvm directory:



vlog -sv ../rtl/\*.sv

UVM

vlog -sv ddr5\_if.sv ddr5\_pkg.sv tb\_top.sv

Current Verification Status



The complete RTL hierarchy compiles successfully with zero compiler errors.



The UVM environment also compiles successfully.



The full constrained-random UVM simulation is currently limited by the Questa FPGA Starter Edition license available in the development environment. The installed license does not provide the svverification feature required for SystemVerilog randomization and functional coverage.



Therefore, this repository does not claim complete constrained-random UVM functional verification.



Future Work

Directed functional verification

DDR5 behavioral DRAM model

Read-after-write verification

Timing constraint verification

Assertion-based verification

Constrained-random testing

Functional coverage closure

Protocol compliance refinement

FPGA implementation and hardware validation

Status



RTL: Compiles successfully

UVM architecture: Implemented and compiles successfully

Full UVM execution: License limited

Project: Proof of concept


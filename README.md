# Linked List Implementation in Verilog

## Overview
This project implements a fully functional linked list data structure in hardware using Verilog HDL. The design is targeted for the Basys 3 FPGA board and provides interactive operations through switches, buttons, and displays real-time feedback on 7-segment displays and LEDs.

## Features
- **Dynamic Memory Management**: Implements a free list for efficient node allocation and deallocation
- **Multiple Operations**:
  - Insert at Head
  - Insert at Tail
  - Delete by Value
  - Traverse List
- **Visual Feedback**: 7-segment display shows operation status and data values
- **Error Handling**: LED indicators for overflow and underflow conditions
- **Debounced Input**: Hardware debouncing for reliable button operation

## Hardware Requirements
- **FPGA Board**: Basys 3 (Artix-7)
- **Clock**: 100 MHz onboard clock
- **Inputs**:
  - 8 switches (SW0-SW7) for data input
  - 3 switches for operation selection
  - 1 button (BTNC) for reset
- **Outputs**:
  - 4-digit 7-segment display
  - 2 LEDs (overflow/underflow indicators)

## Architecture

### Memory Organization
- **Data Memory**: Stores 8-bit data values for up to 32 nodes
- **Next Pointer Memory**: Stores 6-bit indices pointing to the next node
- **Special Index Values**:
  - `6'd63` (0x3F): NULL pointer indicating end of list or unallocated

### Operation Codes
| Operation | Code | Description |
|-----------|------|-------------|
| IDLE | `3'b000` | No operation |
| INSERT_H | `3'b100` | Insert data at head of list |
| INSERT_T | `3'b101` | Insert data at tail of list |
| DELETE | `3'b110` | Delete first node matching input data |
| TRAVERSE | `3'b111` | Display all nodes sequentially (3 sec each) |

### State Machine (DELETE Operation)
The DELETE operation uses a 4-state FSM:
1. **S_IDLE**: Waiting for operation
2. **S_DELETE_SEARCH**: Searching for matching node
3. **S_DELETE_FOUND**: Unlinking and freeing the node
4. **S_DELETE_DONE**: Operation complete

## Display Codes

### 7-Segment Display Format
- **Digits 0-1** (rightmost): Display data value in hexadecimal
- **Digits 2-3** (leftmost): Display operation status

### Status Messages
| Display | Meaning |
|---------|---------|
| `"SH"` | Successful insert at head |
| `"St"` | Successful insert at tail |
| `"d-"` | Delete operation complete |
| `"F-"` | Delete failed (value not found) |
| `"rSt"` | Reset in progress |

### LED Indicators
- **LED_over**: Lights up when attempting to insert into a full list (>32 nodes)
- **LED_under**: Lights up when attempting to delete from an empty list

## Usage Instructions

### 1. Reset
- Press **BTNC** to reset the system
- Display shows "rSt" for ~5 seconds
- All pointers are reinitialized, list is empty

### 2. Insert at Head
- Set operation switches to `100`
- Set data switches (SW0-SW7) to desired value
- Display shows "SH" followed by the inserted value

### 3. Insert at Tail
- Set operation switches to `101`
- Set data switches (SW0-SW7) to desired value
- Display shows "St" followed by the inserted value

### 4. Delete by Value
- Set operation switches to `110`
- Set data switches (SW0-SW7) to value you want to delete
- Display shows "d-" if found and deleted, "F-" if not found

### 5. Traverse List
- Set operation switches to `111`
- Each node's value displays for 3 seconds sequentially
- Automatically stops at end of list

## File Structure
```
├── lab_7.v              # Main linked list module
├── lab_7_tb.v           # Testbench for simulation
├── lab_7.xdc            # Basys 3 constraints file
└── lab_7.bit            # Programming bitstream
```

## Module Hierarchy
```
linked_list (Top Module)
├── debouncer           # Button debouncing
└── anode_choice        # 7-segment display multiplexing
```

## Parameters
- `N = 32`: Maximum number of nodes (default)
- `reset_count = 33'd500000000`: Reset display timer (~5 sec @ 100MHz)

## Implementation Details

### Free List Management
- All nodes initially linked in a free list (0→1→2→...→31→NULL)
- Allocations take from the head of free list
- Deallocations return nodes to the head of free list

### Pointer Structure
- `head`: Points to first node in linked list
- `tail`: Points to last node in linked list
- `free_ptr`: Points to first available free node

### Timing
- **Reset Display**: 5 seconds
- **Traverse Delay**: 3 seconds per node (300M clock cycles @ 100MHz)
- **Debounce Time**: ~10ms

## Synthesis Information
- **Target Device**: XC7A35T-1CPG236C (Basys 3)
- **Maximum Frequency**: Dependent on synthesis results
- **Resource Usage**: Minimal LUTs and registers for 32-node configuration

## Testing
Run the provided testbench (`lab_7_tb.v`) to verify:
- Insert operations at head and tail
- Delete operations for existing and non-existing values
- Traverse functionality
- Overflow and underflow detection
- Edge cases (empty list, full list, single node)

## Programming the FPGA
1. Open Vivado and create/open your project
2. Add all source files (`.v` and `.xdc`)
3. Generate bitstream or use provided `.bit` file
4. Connect Basys 3 board via USB
5. Program device using Hardware Manager

## Troubleshooting
- **Display not working**: Check clock frequency and anode_choice module
- **Buttons not responding**: Verify debouncer timing parameters
- **Incorrect operations**: Ensure operation code switches are set correctly
- **LEDs always on**: Check for overflow/underflow conditions, press reset

## Future Enhancements
- Add sorted insertion capability
- Implement doubly-linked list
- Add display of node count
- Serial interface for PC communication
- Support for larger data widths


---
*For questions or issues, please refer to the course documentation or contact your instructor.*

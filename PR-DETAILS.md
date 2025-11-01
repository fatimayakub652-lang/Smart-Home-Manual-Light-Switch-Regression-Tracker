## Overview

This pull request introduces two comprehensive smart contracts that analyze and simulate the degradation of smart home automation systems, focusing on the critical threshold where manual intervention becomes more efficient than voice-activated controls.

## What's New

### Voice Command Latency vs Limb Movement Threshold Contract

A sophisticated tracking system that measures and compares voice command response times against physical switch actuation speeds.

**Key Features:**
- Real-time latency measurement for voice commands
- Physical switch actuation time tracking
- User-specific threshold configuration
- Device performance analytics
- Frustration level calculations
- Threshold breach detection and reporting

**Data Structures:**
- Voice command records with timestamps and latency metrics
- Switch actuation logs with duration measurements
- User statistics aggregation
- Device-specific performance tracking
- Configurable threshold settings per user

### Routine Cascade Failure Simulator Contract

A comprehensive simulation framework for modeling how individual automation failures propagate through interdependent smart home routines.

**Key Features:**
- Routine creation and dependency management
- Cascade failure simulation engine
- Failure propagation depth tracking
- System health scoring
- Recovery time estimation
- Resilience metrics collection

**Data Structures:**
- Smart home routine definitions with priority levels
- Dependency relationship mapping
- Cascade simulation results
- Failure history tracking
- System-wide resilience metrics

## Technical Details

**Language:** Clarity (Stacks Blockchain)

**Contract Lines:**
- `voice-command-latency-vs-limb-movement-threshold.clar`: 321 lines
- `routine-cascade-failure-simulator.clar`: 393 lines

**Architecture:**
- Independent contract operation (no cross-contract calls)
- No trait dependencies for maximum clarity
- Efficient data structure design with maps and data variables
- Comprehensive error handling with custom error codes

## Implementation Highlights

### Voice Command Contract
- Tracks individual command executions with full metadata
- Calculates moving averages for latency trends
- Detects threshold crossovers automatically
- Provides detailed device-level performance metrics
- Allows user-specific threshold customization

### Cascade Simulator Contract
- Models routine dependencies with critical path analysis
- Simulates failure propagation with depth limiting
- Calculates system-wide health degradation
- Estimates recovery time based on cascade complexity
- Prevents circular dependencies

## Data Validation

Both contracts include:
- Input validation for all public functions
- Owner-only administrative functions
- Proper error codes for different failure scenarios
- Safe arithmetic operations
- Type-safe data structures

## Testing

Contracts validated with:
- `clarinet check`: All syntax checks passed
- No critical errors
- Warnings are informational only (unchecked input data is intentional for user-provided metrics)

## Use Cases

1. **Performance Monitoring**: Track voice assistant responsiveness over time
2. **User Behavior Analysis**: Identify when users revert to manual controls
3. **System Reliability**: Model automation failure impacts
4. **Optimization Guidance**: Determine optimal automation complexity levels

## Future Enhancements

Potential areas for expansion:
- Integration with real IoT device telemetry
- Machine learning predictions for failure cascades
- Multi-user household analytics
- Cross-chain interoperability for device networks

## Breaking Changes

None - This is the initial implementation.

## Migration Guide

N/A - Initial release.

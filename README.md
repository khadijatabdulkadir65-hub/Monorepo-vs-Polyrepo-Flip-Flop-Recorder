# Monorepo-vs-Polyrepo-Flip-Flop-Recorder

## Overview

The Monorepo-vs-Polyrepo-Flip-Flop-Recorder is a Clarity smart contract system that chronicles and tracks architectural philosophy changes in software development organizations. This system humorously documents the cyclical nature of workspace tooling decisions and the ironic patterns that emerge when teams constantly switch between monorepo and polyrepo architectures.

## Purpose

This project serves as a decentralized ledger to:
- Record workspace architecture decisions and their velocities
- Track the frequency of tooling migrations (Lerna → Nx → Turborepo → Rush → separate repos)
- Measure code duplication metrics after repository restructuring
- Provide transparency and historical context for architectural decisions
- Create an immutable record of organizational learning patterns

## Architecture

The system consists of two core smart contracts:

### 1. workspace-tool-churn-velocity
This contract tracks the speed and frequency of cycling through different monorepo/polyrepo management tools. It records:
- Tool migration events
- Time intervals between changes
- Rationale for each switch
- Team size and project metrics at transition time

### 2. shared-code-duplication-irony-meter
This contract measures the ironic phenomenon where code duplication increases after splitting a monorepo "for better separation". It tracks:
- Duplication metrics before and after splits
- Common duplicated utility patterns
- Code maintenance overhead
- Cross-repository synchronization issues

## Key Features

- **Immutable Historical Record**: All architectural decisions are permanently recorded on the blockchain
- **Velocity Tracking**: Calculates churn rates and provides trend analysis
- **Duplication Metrics**: Quantifies code duplication across repository boundaries
- **Decision Context**: Captures the reasoning behind each architectural shift
- **Pattern Recognition**: Identifies recurring cycles and organizational learning opportunities

## Smart Contract Details

### Data Structures
- Decision records with timestamps and metadata
- Tool transition logs
- Code duplication measurements
- Team composition snapshots

### Core Functions
- Recording new architectural decisions
- Calculating churn velocity
- Measuring duplication ratios
- Querying historical patterns
- Generating insight reports

## Use Cases

1. **Engineering Leadership**: Track architectural decision patterns over time
2. **Team Retrospectives**: Analyze past decisions and their outcomes
3. **Organizational Learning**: Identify patterns to break unproductive cycles
4. **Industry Research**: Study common patterns across multiple organizations
5. **Onboarding**: Help new team members understand architectural evolution

## Technical Stack

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Development Tool**: Clarinet
- **Testing Framework**: Clarinet Test Suite

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Monorepo-vs-Polyrepo-Flip-Flop-Recorder

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Development

```bash
# Create new contracts
clarinet contract new <contract-name>

# Check contract syntax
clarinet check

# Run interactive console
clarinet console
```

## Contract Interactions

### Recording a Tool Change
```clarity
(contract-call? .workspace-tool-churn-velocity record-tool-change 
  "Turborepo" 
  "Migrating for better caching" 
  u15)
```

### Measuring Duplication
```clarity
(contract-call? .shared-code-duplication-irony-meter measure-duplication
  "utils-package"
  u250
  u890)
```

## Contributing

Contributions are welcome! Please ensure all contracts pass `clarinet check` before submitting pull requests.

## License

MIT License - Feel free to use and modify for your needs.

## Acknowledgments

This project is inspired by the real-world experiences of development teams navigating the complex landscape of monorepo vs polyrepo architectures, and the tools that promise to make everything better (until the next tool comes along).

## Contact

For questions, issues, or contributions, please open an issue on GitHub.

---

*"The definition of insanity is switching to a monorepo for the third time and expecting different results."* - Anonymous Engineering Manager

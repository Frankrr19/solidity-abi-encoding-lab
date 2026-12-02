# Solidity ABI Encoding Lab

![Solidity](https://img.shields.io/badge/Solidity-Smart_Contracts-363636?logo=solidity)
![Foundry](https://img.shields.io/badge/Foundry-Testing-orange)
![Coverage](https://img.shields.io/badge/Coverage-100%25-brightgreen)
![DeFi](https://img.shields.io/badge/DeFi-ABI_Encoding-blue)

## Overview

A Solidity laboratory focused on ABI encoding, cryptographic
hashing and decentralized finance (DeFi) data structures.

This project explores different data encoding techniques
using Solidity, with comprehensive unit testing and code
coverage analysis using Foundry and LCOV.

## Features

- ABI encoding with abi.encodePacked()
- Cryptographic hashing with keccak256()
- DeFi transaction identifiers
- Limit order encoding
- Yield farming position encoding
- Flash loan data encoding
- Staking pool configuration
- Multi-pool user identifiers
- Yield strategy encoding
- Cross-chain bridge data encoding
- Stop loss orders
- Take profit orders
- Trailing stop orders

## Tech Stack

| Technology | Purpose |
|------------|---------|
| Solidity | Smart contract development |
| Foundry | Development and testing framework |
| Forge | Compilation and unit testing |
| LCOV | Code coverage analysis |
| GenHTML | Visual coverage reports |
| GitHub Actions | Continuous integration |

## Project Structure

```text
.
├── .github/workflows/
├── src/
│   └── ABIEncoderDemo.sol
├── test/
│   └── ABIEncoderDemo.t.sol
├── lib/
├── foundry.toml
├── foundry.lock
└── README.md
```

## Installation

Clone the repository and install its dependencies:

```bash
git clone --recurse-submodules <repository-url>
cd solidity-abi-encoding-lab
forge build
```

## Testing

The test suite follows the Arrange, Act, Assert (AAA)
pattern and includes:

- Unit testing
- Successful execution scenarios
- Revert testing
- Input validation
- ABI encoding verification
- Cryptographic hash verification

Run all tests:

```bash
forge test
```

Run tests with detailed traces:

```bash
forge test -vvvv
```

## Code Coverage

Latest local coverage results:

| Metric | Covered | Coverage |
|--------|---------|----------|
| Lines | 50/50 | 100% |
| Functions | 14/14 | 100% |
| Branches | 4/4 | 100% |

Generate a coverage report:

```bash
forge coverage
```

Generate an LCOV report:

```bash
forge coverage --report lcov
```

Install LCOV on macOS:

```bash
brew install lcov
```

Generate the HTML coverage report:

```bash
genhtml lcov.info --branch-coverage --output-dir coverage
```

Open the coverage report on macOS:

```bash
open coverage/index.html
```

## Continuous Integration

GitHub Actions automatically builds the project,
executes the test suite and verifies code coverage
on every push and pull request targeting the main branch.

## Learning Objectives

- Understand Solidity ABI encoding mechanisms.
- Explore cryptographic hashing in smart contracts.
- Model common DeFi data structures.
- Develop comprehensive smart contract unit tests.
- Analyze and maintain code coverage.
- Apply professional blockchain development practices.

## Disclaimer

This project was developed for educational and research
purposes. The smart contracts have not been independently
audited and are not intended for production use.

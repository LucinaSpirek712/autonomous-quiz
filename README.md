# Autonomous Quiz Platform

## Overview

Autonomous Quiz is an on-chain quiz solution that focuses on security, composability, and transparent accounting. The platform enables decentralized quiz creation, participation tracking, and reward distribution with full blockchain transparency and immutable record-keeping.

## Core Features

- **On-Chain Quiz Management**: Create and manage quizzes entirely on the blockchain
- **Automated Scoring**: Trustless answer verification and score calculation
- **Reward Distribution**: Automated prize allocation based on performance
- **Transparent Accounting**: All financial operations visible on-chain
- **Composable Architecture**: Designed for integration with other protocols
- **Upgrade System**: Controller pattern for future improvements
- **Permission Management**: Granular access control for quiz operations

## Architecture

The platform centers around a core controller contract:

### Quiz Controller Contract

The `quiz-controller` contract handles all business logic and system operations:

- **Quiz Creation**: Define quizzes with questions, answers, and rewards
- **Participation Management**: Track participants and submissions
- **Answer Verification**: Validate submissions against correct answers
- **Score Calculation**: Automated scoring based on correct responses
- **Reward Distribution**: Fair allocation of prizes to winners
- **Upgrade Management**: Support for protocol upgrades
- **Permission System**: Role-based access control

## Use Cases

- **Educational Platforms**: On-chain knowledge assessment and certification
- **Marketing Campaigns**: Engagement quizzes with token rewards
- **Community Governance**: Knowledge requirements for voting rights
- **Skill Verification**: Prove expertise in specific domains
- **Gaming Incentives**: Quiz-based rewards in gaming ecosystems
- **Training Programs**: Employee or user onboarding with verification

## Technical Stack

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
git clone <repository-url>
cd autonomous-quiz
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Deploy to devnet
clarinet integrate
```

## Contract Specifications

### Quiz Data Structure

Quizzes contain:
- Quiz ID (unique identifier)
- Creator address
- Question count
- Correct answer hashes
- Reward pool amount
- Participant limit
- Status (active/completed)
- Start and end times

### Participation Data

Participant records include:
- Participant address
- Quiz ID
- Submission timestamp
- Answer hash
- Score
- Reward claimed status

### Key Functions

- `create-quiz`: Initialize new quiz with parameters
- `submit-answers`: Participant submits quiz responses
- `calculate-score`: Verify answers and compute score
- `distribute-rewards`: Allocate prizes to winners
- `get-quiz-info`: Query quiz details
- `get-participant-score`: Retrieve participant results

## Quiz Mechanics

### Creation Process

1. Quiz creator defines questions and answers
2. Creator sets reward pool and participant limits
3. Quiz activated with start/end times
4. Participants can submit during active period

### Submission & Scoring

- Participants submit answer hashes
- Smart contract verifies against correct answers
- Scores calculated automatically
- Rankings determined for reward distribution

### Reward System

- Proportional rewards based on scores
- Top performers receive larger shares
- Automatic distribution upon quiz completion
- Transparent allocation visible on-chain

## Security Considerations

- Answer hashing prevents cheating
- Time-locked submissions
- Immutable quiz parameters once created
- Transparent reward distribution
- Protection against double-submission
- Upgrade safeguards

## Composability Features

The platform is designed for integration:
- Standard interfaces for other protocols
- Modular architecture
- Event emission for tracking
- Pluggable reward mechanisms

## Upgrade System

The controller pattern enables:
- Protocol improvements without migration
- Backward compatibility maintenance
- Governance-controlled upgrades
- Smooth transition mechanisms

## Contributing

Contributions are welcome! Please ensure all contracts pass `clarinet check` before submitting pull requests.

## License

MIT License

## Support

For issues and questions, please open an issue on GitHub.

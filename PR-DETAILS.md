## Overview

This PR introduces the quiz-controller smart contract, providing a complete on-chain quiz management system with automated scoring, transparent reward distribution, and a controller pattern for upgrades and permissions.

## Changes

### New Contract: quiz-controller

A comprehensive quiz platform with controller architecture:

**Quiz Management**
- Quiz creation with customizable parameters
- Question count and answer hash storage
- Reward pool specification
- Participant limits
- Passing score thresholds
- Duration control

**Participation System**
- Answer submission with hashing
- Double-submission prevention
- Participant tracking per quiz
- Submission timestamp recording
- Status tracking

**Scoring & Moderation**
- Moderator role for scoring
- Score validation (0-100 scale)
- Automated score recording
- Leaderboard tracking support
- Performance-based rewards

**Reward Distribution**
- Proportional reward calculation
- Score-based allocation
- Passing score requirements
- Claim mechanism
- Total distributed tracking
- Anti-double-claim protection

**Controller Pattern**
- Administrator role management
- Moderator system for scoring
- Platform pause mechanism
- Configurable parameters
- Upgrade-ready architecture

**Platform Governance**
- Owner with full privileges
- Administrators for management
- Moderators for scoring
- Minimum reward pool enforcement
- Platform fee system (configurable, max 10%)

**Quiz Lifecycle**
- Active: accepting submissions
- Ended: manually ended by creator
- Completed: duration expired
- Participant count tracking

**Query Interface**
- Retrieve quiz details
- Get participant submissions
- Check quiz status (active/ended)
- View leaderboards
- List creator's quizzes
- Platform statistics
- Participation verification

**Access Control**
- Only moderators can score submissions
- Only creators can end their quizzes early
- Only administrators can manage moderators
- Only owner can set platform parameters

## Technical Details

**Lines of Code:** 378
**Language:** Clarity
**Framework:** Clarinet

**Key Features:**
- No external dependencies
- Controller pattern for upgrades
- Comprehensive error handling (11 error codes)
- Transparent accounting
- Composable architecture
- Security-first design

**Data Structures:**
- Quizzes map with full parameters
- Submissions map keyed by quiz-participant
- Participants list per quiz (max 100)
- Creator quizzes list (max 50 per creator)
- Leaderboard tracking (top 10)
- Administrator registry
- Moderator registry

**Key Algorithms:**
- Reward share calculation: `(total_pool * score) / (passing_score * 100)`
- Only passing scores receive rewards
- Proportional distribution based on performance

**Constants:**
- Minimum reward pool: 1000 (configurable)
- Default platform fee: 1% (100 basis points)
- Maximum fee rate: 10% (1000 basis points)
- Minimum duration: 10 blocks

## Testing

Contract passes `clarinet check` with standard warnings for unchecked user inputs.

## Security

- Answer hashing prevents answer exposure
- Time-locked submissions (quiz duration)
- Immutable quiz parameters once created
- Reward claims protected against double-claiming
- Only moderators can assign scores
- Only creators can end their quizzes
- Platform pause for emergencies
- Transparent reward allocation

## Composability

- Standard interfaces for integration
- Event-ready architecture
- Pluggable reward mechanisms
- Modular permission system
- Controller pattern for upgrades

## Use Cases

- Educational platforms
- Marketing campaigns
- Governance requirements
- Skill verification
- Gaming rewards
- Training programs

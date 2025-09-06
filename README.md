# Pathbit - Career Pathway Tokens

## Overview

Pathbit is a blockchain-based career development tracking system built on the Stacks blockchain using Clarity smart contracts. It enables organizations to track youth skill development over time through tokenized achievement systems, creating transparent and verifiable career progression pathways.

## System Architecture

The Pathbit system consists of two main smart contracts:

### 1. Pathbit Core Contract (`pathbit.clar`)
- **Token Management**: Issues and manages career pathway tokens (PBT)
- **Skill Tracking**: Records skill achievements and competency levels
- **Career Pathways**: Defines and tracks progression through various career paths
- **Achievement System**: Awards tokens based on completed milestones
- **Youth Profiles**: Maintains comprehensive skill and achievement records

### 2. Skills Registry Contract (`skills-registry.clar`)
- **Skill Definitions**: Maintains a registry of all recognized skills
- **Competency Levels**: Defines skill proficiency levels (Beginner, Intermediate, Advanced, Expert)
- **Career Path Templates**: Stores career pathway requirements and progressions
- **Validation Logic**: Ensures skill achievements meet defined criteria

## Key Features

### Token Economics
- **Pathbit Tokens (PBT)**: Earned through skill achievements and milestone completion
- **Skill Badges**: Non-fungible representations of specific competencies
- **Career Certificates**: Tokens representing completed career pathway levels

### Skill Tracking System
- **Multi-dimensional Skills**: Technical, soft skills, industry-specific competencies
- **Progressive Leveling**: Four-tier competency system (1-4: Beginner to Expert)
- **Time-stamped Records**: Permanent, auditable skill achievement history
- **Mentor Verification**: Skills validated by approved mentors or instructors

### Career Pathway Management
- **Flexible Pathways**: Customizable career progression routes
- **Prerequisite System**: Skill dependencies for pathway advancement
- **Milestone Rewards**: Token incentives for completing pathway stages
- **Cross-pathway Skills**: Recognition of transferable competencies

## Technology Stack

- **Blockchain**: Stacks (STX)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest with TypeScript
- **Version Control**: Git with GitHub integration

## Smart Contract Architecture

### Data Structures

#### Youth Profiles
```clarity
{
  user-id: principal,
  total-tokens: uint,
  skills: (map skill-id competency-level),
  active-pathways: (list pathway-id),
  achievements: (list achievement-record),
  created-at: uint,
  last-updated: uint
}
```

#### Skill Definitions
```clarity
{
  skill-id: uint,
  name: (string-ascii 50),
  category: (string-ascii 30),
  description: (string-ascii 200),
  max-level: uint,
  token-reward: uint
}
```

#### Career Pathways
```clarity
{
  pathway-id: uint,
  name: (string-ascii 50),
  required-skills: (list skill-requirement),
  total-levels: uint,
  completion-reward: uint
}
```

## Core Functions

### Token Management
- `mint-tokens`: Award tokens for achievements
- `get-balance`: Check user token balance
- `transfer-tokens`: Enable token transfers (if permitted)

### Skill Management
- `record-skill-achievement`: Log new skill competencies
- `update-skill-level`: Advance existing skill proficiency
- `get-user-skills`: Retrieve all user skills and levels
- `validate-skill-prerequisite`: Check skill dependencies

### Career Pathway Functions
- `enroll-in-pathway`: Join a career development track
- `check-pathway-progress`: Assess completion status
- `complete-pathway-level`: Advance to next pathway stage
- `get-pathway-requirements`: List required skills for progression

### Administrative Functions
- `register-new-skill`: Add skills to the registry
- `create-career-pathway`: Define new progression routes
- `add-mentor`: Authorize skill validators
- `update-pathway-requirements`: Modify existing career tracks

## Security Features

- **Access Control**: Role-based permissions for different user types
- **Input Validation**: Comprehensive parameter checking
- **Overflow Protection**: Safe arithmetic operations
- **Mentor Verification**: Skills must be validated by authorized personnel
- **Immutable Records**: Achievement history cannot be altered

## Use Cases

### Educational Institutions
- Track student skill development across curricula
- Issue verifiable certificates and credentials
- Monitor program effectiveness through achievement analytics

### Youth Development Organizations
- Gamify skill-building activities with token rewards
- Create clear progression pathways for participants
- Enable skill-based matching with opportunities

### Employers and Recruiters
- Verify candidate skills through blockchain records
- Identify talent based on specific competency combinations
- Support apprenticeship and internship programs

### Government and NGOs
- Implement transparent workforce development programs
- Track program outcomes and participant progress
- Enable portable credentials across organizations

## Development Roadmap

### Phase 1: Core Implementation ✅
- Basic token functionality
- Skill registration and tracking
- Simple career pathway management
- Mentor validation system

### Phase 2: Enhanced Features (Planned)
- Cross-contract skill transfers
- Advanced analytics and reporting
- Mobile application integration
- Employer partnership portal

### Phase 3: Ecosystem Expansion (Future)
- Multi-organization skill recognition
- Credential marketplace
- AI-powered pathway recommendations
- Integration with job placement platforms

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git configured with GitHub CLI

### Installation
1. Clone this repository
2. Run `npm install` to install dependencies
3. Use `clarinet check` to validate contracts
4. Run `npm test` to execute test suite

### Testing
The project includes comprehensive tests covering:
- Contract deployment and initialization
- Token minting and management
- Skill registration and validation
- Career pathway progression
- Error handling and edge cases

## Contributing

This project follows standard GitHub workflow:
1. Fork the repository
2. Create feature branches from `development`
3. Submit pull requests with detailed descriptions
4. Ensure all tests pass before submission

## License

This project is open source and available under the MIT License.

## Contact

For questions, suggestions, or collaboration opportunities, please open an issue in this repository.

---

**Pathbit** - Empowering youth through transparent, verifiable career development tracking.

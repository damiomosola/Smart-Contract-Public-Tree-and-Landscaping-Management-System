# Smart Contract Public Tree and Landscaping Management System

A comprehensive blockchain-based system for managing public tree and landscaping operations using Clarity smart contracts on the Stacks blockchain.

## System Overview

This system consists of five interconnected smart contracts that manage different aspects of public tree and landscaping maintenance:

### 1. Tree Pruning Contract (`tree-pruning.clar`)
- Coordinates regular trimming and maintenance of street trees and park vegetation
- Schedules pruning activities based on tree species and seasonal requirements
- Tracks maintenance history and contractor assignments

### 2. Tree Removal Contract (`tree-removal.clar`)
- Manages removal of dead, diseased, or hazardous trees on public property
- Handles approval workflows and safety assessments
- Coordinates with utility companies and emergency services

### 3. Landscaping Maintenance Contract (`landscaping-maintenance.clar`)
- Coordinates care of grass, flowers, and shrubs in public spaces
- Manages seasonal maintenance schedules and resource allocation
- Tracks maintenance quality and completion status

### 4. Tree Planting Program Contract (`tree-planting.clar`)
- Manages urban forestry initiatives and community tree planting events
- Coordinates species selection and planting locations
- Tracks growth progress and survival rates

### 5. Pest and Disease Monitoring Contract (`pest-monitoring.clar`)
- Tracks tree health and coordinates treatment for insect infestations
- Monitors disease outbreaks and implements prevention strategies
- Maintains treatment history and effectiveness data

## Key Features

- **Decentralized Management**: Each contract operates independently while maintaining data integrity
- **Role-Based Access**: Different permission levels for administrators, contractors, and inspectors
- **Comprehensive Tracking**: Full audit trail of all maintenance activities
- **Resource Management**: Efficient allocation of budgets and personnel
- **Public Transparency**: All activities recorded on the blockchain for public accountability

## Contract Architecture

Each contract follows a consistent pattern:
- Administrative functions for system management
- Core business logic for specific operations
- Data retrieval functions for reporting
- Event logging for transparency

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Installation

\`\`\`bash
git clone <repository-url>
cd tree-management-contracts
npm install
\`\`\`

### Testing

\`\`\`bash
npm test
\`\`\`

### Deployment

\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Usage Examples

### Scheduling Tree Pruning
\`\`\`clarity
(contract-call? .tree-pruning schedule-pruning
u1
"Oak tree on Main St"
u1640995200
tx-sender)
\`\`\`

### Reporting Tree Health Issues
\`\`\`clarity
(contract-call? .pest-monitoring report-issue
u1
"Aphid infestation"
u3
tx-sender)
\`\`\`

### Planting New Trees
\`\`\`clarity
(contract-call? .tree-planting register-planting
"Maple"
"Central Park"
u1640995200
tx-sender)
\`\`\`

## Data Models

### Tree Record
- ID: Unique identifier
- Species: Tree type
- Location: GPS coordinates or address
- Status: Current health status
- Last Maintenance: Timestamp of last service

### Maintenance Activity
- Activity ID: Unique identifier
- Tree ID: Associated tree
- Type: Pruning, removal, treatment, etc.
- Contractor: Assigned service provider
- Completion Status: Pending, in-progress, completed

## Error Codes

- `ERR-NOT-AUTHORIZED (u100)`: Insufficient permissions
- `ERR-INVALID-INPUT (u101)`: Invalid parameter values
- `ERR-NOT-FOUND (u102)`: Record not found
- `ERR-ALREADY-EXISTS (u103)`: Duplicate record
- `ERR-INVALID-STATUS (u104)`: Invalid status transition

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

MIT License - see LICENSE file for details


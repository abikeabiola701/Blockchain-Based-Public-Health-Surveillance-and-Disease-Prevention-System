# Blockchain-Based Public Health Surveillance and Disease Prevention System

A comprehensive decentralized system for monitoring public health metrics while maintaining privacy and data integrity through blockchain technology.

## System Overview

This system consists of five interconnected smart contracts that handle different aspects of public health surveillance:

1. **Infectious Disease Tracking** - Monitors disease spread patterns while protecting patient privacy
2. **Vaccination Coverage Monitoring** - Tracks immunization rates and identifies under-vaccinated populations
3. **Food Safety Inspection** - Manages restaurant and food facility inspections to prevent foodborne illness
4. **Air Quality Monitoring** - Tracks pollution levels and issues health warnings when necessary
5. **Water Quality Testing** - Monitors drinking water safety and alerts authorities to contamination

## Key Features

### Privacy Protection
- Patient data is anonymized using hash-based identifiers
- Geographic data uses zone-based aggregation instead of exact locations
- Sensitive health information is encrypted before storage

### Data Integrity
- All health data is immutably recorded on the blockchain
- Cryptographic verification ensures data authenticity
- Multi-signature requirements for critical health alerts

### Real-time Monitoring
- Automated threshold monitoring for disease outbreaks
- Instant alerts for contamination events
- Trend analysis for preventive measures

### Regulatory Compliance
- Role-based access control for health authorities
- Audit trails for all data modifications
- Compliance with health data protection regulations

## Contract Architecture

### Disease Tracking Contract
- Records anonymized case reports
- Tracks disease spread patterns by geographic zones
- Generates outbreak alerts when thresholds are exceeded
- Maintains historical data for epidemiological analysis

### Vaccination Monitoring Contract
- Tracks vaccination rates by demographic groups
- Identifies under-vaccinated populations
- Monitors vaccine inventory and distribution
- Generates coverage reports for health planning

### Food Safety Contract
- Records inspection results for food facilities
- Tracks violation patterns and compliance scores
- Issues closure orders for critical violations
- Maintains certification status for establishments

### Air Quality Contract
- Records pollution measurements from monitoring stations
- Tracks air quality index (AQI) trends
- Issues health warnings for sensitive populations
- Maintains historical pollution data

### Water Quality Contract
- Records water testing results from various sources
- Monitors contamination levels and safety parameters
- Issues boil-water advisories and contamination alerts
- Tracks compliance with drinking water standards

## Data Models

### Geographic Zones
All location data uses predefined geographic zones to protect privacy while enabling meaningful analysis:
- Zone ID: Unique identifier for geographic area
- Population: Approximate population count
- Risk Level: Current health risk assessment

### Health Authorities
Role-based access system for authorized personnel:
- Authority ID: Unique identifier
- Role: Inspector, Analyst, Administrator, Emergency Responder
- Jurisdiction: Geographic areas of responsibility
- Permissions: Specific actions authorized

### Alert System
Automated monitoring and notification system:
- Alert Type: Disease outbreak, contamination, air quality, etc.
- Severity Level: Low, Medium, High, Critical
- Geographic Scope: Affected zones
- Response Actions: Recommended public health measures

## Security Measures

### Access Control
- Multi-signature requirements for critical operations
- Role-based permissions for different user types
- Time-locked emergency procedures

### Data Protection
- Hash-based anonymization of personal identifiers
- Encryption of sensitive health information
- Geographic aggregation to prevent location tracking

### Audit Trail
- Complete history of all data modifications
- Cryptographic verification of data integrity
- Immutable record of all health alerts and responses

## Installation and Setup

### Prerequisites
- Clarinet CLI tool
- Node.js and npm
- Stacks blockchain testnet access

### Installation Steps

1. Clone the repository:
   \`\`\`bash
   git clone <repository-url>
   cd public-health-surveillance
   \`\`\`

2. Install dependencies:
   \`\`\`bash
   npm install
   \`\`\`

3. Initialize Clarinet project:
   \`\`\`bash
   clarinet check
   \`\`\`

4. Run tests:
   \`\`\`bash
   npm test
   \`\`\`

5. Deploy contracts:
   \`\`\`bash
   clarinet deploy --testnet
   \`\`\`

## Usage Examples

### Recording Disease Cases
\`\`\`clarity
(contract-call? .disease-tracking record-case
u1001 ;; zone-id
"COVID-19" ;; disease-type
u25 ;; age-group
"confirmed" ;; case-status
)
\`\`\`

### Updating Vaccination Data
\`\`\`clarity
(contract-call? .vaccination-monitoring update-coverage
u1001 ;; zone-id
"COVID-19" ;; vaccine-type
u85 ;; coverage-percentage
)
\`\`\`

### Recording Food Inspection
\`\`\`clarity
(contract-call? .food-safety record-inspection
"REST001" ;; facility-id
u85 ;; inspection-score
(list "temperature-violation") ;; violations
)
\`\`\`

## Testing

The system includes comprehensive tests for all contracts:

\`\`\`bash
npm test
\`\`\`

Tests cover:
- Contract deployment and initialization
- Data recording and retrieval
- Alert generation and thresholds
- Access control and permissions
- Error handling and edge cases

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions or support, please open an issue in the GitHub repository or contact the development team.

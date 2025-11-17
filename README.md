# Commercial Building Emergency Exit Lighting Testing

A life safety platform built on Stacks blockchain for conducting monthly emergency exit lighting tests, documenting functionality, and ensuring emergency egress lighting compliance in commercial buildings.

## Overview

Emergency exit lighting systems are critical life safety components in commercial buildings. This platform provides a decentralized, transparent, and tamper-proof system for tracking monthly testing requirements, documenting battery backup performance, verifying illumination levels, coordinating repairs, and ensuring emergency lighting reliability.

## Features

### Core Functionality

- **Monthly Testing Management**: Schedule and track required monthly emergency lighting tests
- **Battery Backup Documentation**: Record battery performance during 90-minute discharge tests
- **Illumination Verification**: Document light output levels and fixture functionality
- **Repair Coordination**: Track deficiencies and coordinate timely repairs
- **Compliance Reporting**: Generate audit trails for regulatory inspections
- **Maintenance History**: Immutable records of all testing and maintenance activities

### Smart Contract Capabilities

- Test scheduling and execution tracking
- Fixture inventory management
- Test result documentation with timestamps
- Deficiency tracking and resolution
- Compliance status monitoring
- Historical data retention for regulatory requirements

## Technical Architecture

### Contract: exit-lighting-tester

The `exit-lighting-tester` contract manages all aspects of emergency exit lighting testing and maintenance:

- **Test Administration**: Records test dates, personnel, and outcomes
- **Fixture Management**: Maintains inventory of emergency lighting fixtures
- **Documentation**: Stores test results, observations, and corrective actions
- **Compliance Tracking**: Monitors testing frequency and regulatory adherence
- **Repair Management**: Tracks identified deficiencies and repair completion

## Use Cases

### Building Maintenance Teams
- Conduct systematic monthly tests across all emergency fixtures
- Document test results with timestamps and observations
- Track battery runtime and illumination quality
- Maintain compliance with NFPA 101 and local fire codes

### Facility Managers
- Monitor testing completion rates across properties
- Review compliance status for regulatory inspections
- Access historical records for due diligence
- Coordinate repairs for failed fixtures

### Fire Safety Inspectors
- Verify testing frequency and documentation
- Review historical compliance records
- Validate corrective action completion
- Access transparent audit trails

### Property Owners
- Demonstrate life safety system maintenance
- Maintain insurance compliance
- Track maintenance costs and trends
- Ensure tenant and occupant safety

## Regulatory Compliance

This platform supports compliance with:

- **NFPA 101** (Life Safety Code): Monthly testing requirements
- **International Fire Code**: Emergency lighting maintenance standards
- **OSHA**: Workplace egress lighting requirements
- **Local Fire Codes**: Jurisdictional testing and documentation requirements

## Getting Started

### Prerequisites

- Clarinet for smart contract development
- Stacks wallet for transaction signing
- Access to building emergency lighting systems

### Installation

```bash
# Clone the repository
git clone https://github.com/suliyatabayomi8/Commercial-building-emergency-exit-lighting-testing.git

# Navigate to project directory
cd Commercial-building-emergency-exit-lighting-testing

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific test suite
clarinet test tests/exit-lighting-tester_test.ts
```

## Data Privacy and Security

- Test records stored on-chain for transparency and immutability
- Role-based access control for authorized personnel
- Audit trails for all system modifications
- Compliance with building security protocols

## Benefits

### For Building Operators
- Systematic testing processes
- Automated compliance tracking
- Reduced liability exposure
- Improved occupant safety

### For Regulatory Compliance
- Transparent documentation
- Immutable audit trails
- Historical record retention
- Simplified inspection processes

### For Occupant Safety
- Reliable emergency egress lighting
- Regular system verification
- Proactive maintenance
- Enhanced building safety

## Future Enhancements

- Integration with building management systems
- Automated test scheduling and reminders
- Mobile app for field testing
- Predictive maintenance analytics
- Multi-building portfolio management
- Integration with fire alarm systems

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a pull request

## License

This project is licensed under the MIT License.

## Support

For questions or support, please open an issue in the GitHub repository.

## Disclaimer

This platform is designed to assist with emergency lighting testing documentation and compliance tracking. Users are responsible for ensuring adherence to all applicable fire codes, life safety regulations, and jurisdictional requirements. Always consult with qualified fire safety professionals and follow manufacturer guidelines for emergency lighting systems.

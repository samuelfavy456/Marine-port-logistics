# Marine Port Logistics

A blockchain-based shipping coordination platform built on Stacks using Clarity smart contracts. This system manages vessel scheduling, container tracking, berth allocation, and cargo loading operations for modern port facilities.

## Overview

The Marine Port Logistics platform provides a decentralized solution for coordinating complex port operations. By leveraging blockchain technology, it ensures transparent, immutable records of all port activities while enabling efficient coordination between shipping lines, terminal operators, and cargo handlers.

## Core Features

### Vessel Management
- **Vessel Registration**: Register vessels with unique identifiers, capacity details, and operator information
- **Arrival Scheduling**: Schedule vessel arrivals with estimated time of arrival (ETA) and departure (ETD)
- **Real-time Status Tracking**: Monitor vessel status throughout port operations (scheduled, berthed, loading, departed)

### Berth Allocation
- **Dynamic Berth Assignment**: Allocate berths to vessels based on availability and vessel requirements
- **Capacity Management**: Track berth capacity and ensure optimal utilization
- **Conflict Prevention**: Prevent double-booking and ensure proper berth allocation

### Container Operations
- **Container Registration**: Track containers with unique identifiers, types, and cargo details
- **Loading Coordination**: Manage container loading sequences and operations
- **Status Monitoring**: Real-time visibility into container status (registered, loaded, in-transit, delivered)

### Port Efficiency Optimization
- **Performance Metrics**: Track key performance indicators (KPIs) for port operations
- **Throughput Monitoring**: Measure container and vessel throughput
- **Operational Analytics**: Generate insights for continuous improvement

## Smart Contract Architecture

### Port Logistics Coordinator Contract
The main contract (`port-logistics-coordinator.clar`) implements:

- **Data Structures**: Maps for vessels, berths, containers, and operational records
- **Access Control**: Role-based permissions for port authorities and operators
- **Validation Logic**: Comprehensive checks to ensure data integrity
- **Event Emissions**: Transaction logs for audit trails and monitoring

## Technical Specifications

### Built With
- **Clarity Language**: Smart contract development
- **Stacks Blockchain**: Layer-1 blockchain for Bitcoin
- **Clarinet**: Development and testing framework

### Prerequisites
- Clarinet >= 2.0.0
- Node.js >= 16.x
- Git

## Installation

```bash
# Clone the repository
git clone https://github.com/samuelfavy456/Marine-port-logistics.git

# Navigate to project directory
cd Marine-port-logistics

# Install dependencies
npm install

# Run Clarinet checks
clarinet check
```

## Development

### Project Structure
```
Marine-port-logistics/
├── contracts/
│   └── port-logistics-coordinator.clar
├── tests/
│   └── port-logistics-coordinator_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
└── README.md
```

### Running Tests
```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/port-logistics-coordinator_test.ts
```

### Contract Deployment
```bash
# Deploy to Devnet
clarinet deploy --devnet

# Deploy to Testnet
clarinet deploy --testnet
```

## Usage Examples

### Register a Vessel
```clarity
(contract-call? .port-logistics-coordinator register-vessel
  u1001
  "MSC GÜLSÜN"
  u23756
  tx-sender)
```

### Allocate Berth
```clarity
(contract-call? .port-logistics-coordinator allocate-berth
  u1
  u1001
  u1735689600
  u1735776000)
```

### Register Container
```clarity
(contract-call? .port-logistics-coordinator register-container
  "MSCU1234567"
  "40HC"
  "Electronics"
  u1001)
```

## Key Functions

| Function | Description | Access |
|----------|-------------|--------|
| `register-vessel` | Register new vessel in the system | Port Authority |
| `allocate-berth` | Assign berth to vessel | Port Authority |
| `register-container` | Register container for shipping | Operators |
| `update-vessel-status` | Update vessel operational status | Port Authority |
| `load-container` | Mark container as loaded | Operators |
| `get-vessel-info` | Retrieve vessel details | Public |
| `get-berth-status` | Check berth availability | Public |

## Security Features

- **Principal-based Authentication**: Only authorized users can execute critical functions
- **Input Validation**: Comprehensive validation of all input parameters
- **Status Checks**: Prevent invalid state transitions
- **Capacity Constraints**: Enforce operational limits and constraints

## Use Cases

1. **Shipping Lines**: Schedule vessel arrivals, track container status
2. **Terminal Operators**: Manage berth allocation, coordinate loading operations
3. **Cargo Handlers**: Track container movements, update loading status
4. **Port Authorities**: Monitor overall port efficiency, generate reports
5. **Customs Officials**: Access container and cargo information for clearance

## Roadmap

- [ ] Integration with IoT sensors for real-time tracking
- [ ] Advanced analytics dashboard
- [ ] Multi-port coordination features
- [ ] Automated billing and settlements
- [ ] Integration with supply chain platforms

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support, please open an issue in the GitHub repository or contact the development team.

## Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Hiro Systems for Clarinet development tools
- Port and maritime industry stakeholders for domain expertise

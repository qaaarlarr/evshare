
EVShare is a blockchain-powered carpool credits system built on Clarity smart contracts. The platform enables peer-to-peer electric vehicle sharing with an integrated credit economy, driver verification, and transparent trip management.

## Overview

EVShare transforms electric vehicle fleet sharing by leveraging smart contracts to manage carpool credits, driver profiles, vehicle registrations, and trip bookings. Users earn credits by offering rides and spend credits to book trips, creating a self-sustaining sharing economy.

## Core Features

### Credit System
- Mint and transfer carpool credits between users
- Earn credits by completing trips as a driver
- Spend credits to book rides as a passenger
- Track credit balances transparently on-chain

### Driver Management
- Register as a verified driver with license information
- Maintain driver ratings and completed trip counts
- Update driver status (active/inactive)
- Reputation system based on trip history

### Vehicle Registry
- Register electric vehicles with detailed specifications
- Track vehicle availability and mileage
- Link vehicles to verified driver owners
- Update vehicle status and maintenance records

### Trip Booking
- Create trip offers with route and pricing details
- Book trips using carpool credits
- Complete trips and automatic credit transfers
- Cancel trips with refund mechanisms
- Rate trips and drivers for quality assurance

### Admin Controls
- Pause/unpause contract operations for maintenance
- Update credit pricing parameters
- Manage minimum credit requirements
- Emergency controls for platform security

## Smart Contract Functions

### User Registration
- `register-driver`: Register as a verified driver with license details
- `update-driver-status`: Activate or deactivate driver account
- `get-driver-info`: Retrieve driver profile and statistics

### Credit Operations
- `purchase-credits`: Buy carpool credits
- `transfer-credits`: Send credits to another user
- `get-credit-balance`: Check credit balance

### Vehicle Management
- `register-vehicle`: Add an EV to the platform
- `update-vehicle-status`: Change vehicle availability
- `get-vehicle-info`: Retrieve vehicle details

### Trip Operations
- `create-trip`: Post a new trip offer
- `book-trip`: Reserve a trip using credits
- `complete-trip`: Finalize trip and transfer credits
- `cancel-trip`: Cancel booking with refund
- `rate-trip`: Provide driver rating after completion

## Technical Specifications

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Credit Standard**: Custom fungible token implementation
- **Data Storage**: On-chain maps and variables
- **Access Control**: Role-based permissions

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd evshare

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Start Clarinet console
clarinet console

# Deploy to devnet
clarinet integrate

# Check contract
clarinet check
```

## Project Structure

```
evshare/
├── contracts/
│   └── evshare.clar          # Main smart contract
├── tests/
│   └── evshare.test.ts       # Contract tests
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── pr-description.md
│   ├── pr-title.txt
│   └── commit-message.txt
├── Clarinet.toml
├── package.json
└── README.md
```

## Security Considerations

- Driver verification required before vehicle registration
- Credit balance checks prevent overdraft
- Trip status validation prevents double-booking
- Admin functions restricted to contract deployer
- Emergency pause mechanism for security incidents

## Use Cases

1. **Daily Commute Sharing**: Drivers offer regular routes, passengers book with credits
2. **Campus Transportation**: Students share EVs using campus-specific credit pools
3. **Corporate Fleet**: Companies manage shared EV fleets for employees
4. **Event Transportation**: Coordinate rides to events with dynamic pricing

## Future Enhancements

- Multi-leg trip routing
- Dynamic pricing based on demand
- Carbon credit integration for EV usage
- Insurance verification on-chain
- Integration with EV charging networks

## License

MIT License

## Contributing

Contributions welcome! Please submit pull requests with clear descriptions and test coverage.

## Support

For issues and questions, please open a GitHub issue or contact the development team.

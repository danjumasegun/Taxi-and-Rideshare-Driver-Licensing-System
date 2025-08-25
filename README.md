# Taxi and Rideshare Driver Licensing System

A comprehensive blockchain-based system for managing taxi and rideshare driver licensing, background verification, and regulatory compliance using Clarity smart contracts.

## System Overview

This system provides a decentralized platform for:

- **Driver Management**: Registration, qualification verification, and license management
- **Vehicle Management**: Vehicle registration, inspection tracking, and insurance verification
- **Safety & Ratings**: Customer feedback system and driver safety ratings
- **Fare Management**: Dynamic fare calculation and payment processing
- **Regulatory Compliance**: Permit management and regulatory oversight

## Smart Contracts

### 1. Driver Management Contract (`driver-management.clar`)
- Driver registration and profile management
- Background check status tracking
- License issuance and renewal
- Driver qualification verification

### 2. Vehicle Management Contract (`vehicle-management.clar`)
- Vehicle registration and documentation
- Insurance verification and tracking
- Vehicle inspection scheduling and results
- Vehicle-driver assignment management

### 3. Safety Rating Contract (`safety-rating.clar`)
- Customer feedback and rating system
- Safety incident reporting
- Driver performance metrics
- Rating aggregation and analysis

### 4. Fare Management Contract (`fare-management.clar`)
- Dynamic fare calculation
- Payment processing and escrow
- Trip cost management
- Revenue tracking

### 5. Regulatory Compliance Contract (`regulatory-compliance.clar`)
- Permit management and tracking
- Regulatory requirement enforcement
- Compliance status monitoring
- Authority oversight functions

## Key Features

- **Decentralized Verification**: Blockchain-based verification of driver credentials
- **Transparent Ratings**: Immutable customer feedback and safety ratings
- **Automated Compliance**: Smart contract enforcement of regulatory requirements
- **Secure Payments**: Escrow-based fare management system
- **Real-time Tracking**: Live status updates for licenses, inspections, and permits

## Data Types

- **Driver Profile**: Personal information, license status, background check results
- **Vehicle Record**: Vehicle details, insurance, inspection history
- **Safety Rating**: Customer feedback, incident reports, performance metrics
- **Fare Record**: Trip details, payment information, cost breakdown
- **Permit Record**: Regulatory permits, compliance status, expiration dates

## Getting Started

1. Deploy contracts in the following order:
    - driver-management.clar
    - vehicle-management.clar
    - safety-rating.clar
    - fare-management.clar
    - regulatory-compliance.clar

2. Initialize system parameters and regulatory requirements

3. Register authorized personnel for background checks and inspections

4. Begin driver and vehicle registration process

## Testing

Run the test suite using Vitest:

\`\`\`bash
npm test

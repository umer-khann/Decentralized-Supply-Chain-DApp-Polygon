# Decentralized Supply Chain Management DApp

This repository contains a decentralized supply chain management system
implemented on the Polygon Amoy testnet. The system ensures transparency,
traceability, and secure product transfers across all supply chain stages.

---

## Overview

The supply chain follows a strict lifecycle:
Manufacturer → Distributor → Retailer → Customer

Each transfer is recorded on-chain and cannot be modified, providing a complete
audit trail for every product.

---

## Key Features

### Role-Based Access Control
- Manufacturer
- Distributor
- Retailer
- Customer
- Admin (participant registration)

---

## Product Management
- Manufacturers can register new products
- Each product has immutable metadata (name, description, owner)
- Ownership transfers are restricted to the next valid role

---

## Transfer Enforcement
- Prevents skipping supply chain stages
- Only the current product owner can initiate a transfer
- Automatically marks products as "Delivered" when reaching the customer

---

## Audit and Transparency
- Public access to product details
- Full ownership and transfer history with timestamps
- All transactions verifiable on Polygonscan

---

## Testing and Deployment
- Developed and tested using Hardhat
- Smart contracts deployed on Polygon Amoy testnet
- Test cases validate:
  - Correct role permissions
  - Sequential transfers
  - Prevention of invalid ownership changes

---

## Frontend
- React-based user interface
- MetaMask wallet integration
- Network detection to ensure correct Polygon network

---

## Technologies Used
- Solidity
- Hardhat
- Polygon (Amoy Testnet)
- React
- MetaMask
- Web3 / Ethers.js

---

## Author
**Muhammad Umer Khan**  
FAST National University of Computer and Emerging Sciences  

This repository is intended for academic and learning purposes.

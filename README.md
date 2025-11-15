# NFThos

## Overview

NFThos is an event ticketing smart contract that issues, sells, and transfers blockchain-secured tickets using a non-fungible token (NFT) model. It ensures transparent ticket creation, verifiable ownership, purchase validation, and secure transfer operations, all enforced on-chain.

## Key Features

* Controlled ticket issuance with a maximum supply cap.
* NFT-based tickets that guarantee unique, tamper-proof ownership records.
* On-chain purchase flow with automatic payment handling.
* Transferable tickets with strict ownership checks.
* Read-only query functions for full visibility into ticket supply, sales, and ownership.

## Contract Components

### Constants

* **CONTRACT_OWNER:** Address authorized to issue new tickets.
* **TICKET_PRICE:** Cost per ticket in microSTX.
* **MAX_TICKETS:** Maximum number of tickets allowed in circulation.

### Data Variables

* **total-tickets:** Tracks total issued tickets.
* **tickets-sold:** Records total purchased tickets.
* **tickets-owned:** Maps each principal to their number of held tickets.

### NFT Definition

* **ticket-nft:** Non-fungible token representing individual event tickets.

### Error Codes

* **ERR_NOT_OWNER:** Unauthorized access for admin-only actions.
* **ERR_SOLD_OUT:** Tickets unavailable for purchase or issuance.
* **ERR_INSUFFICIENT_FUNDS:** Buyer lacks required STX balance.
* **ERR_INVALID_TICKET:** Ticket does not belong to the caller.
* **ERR_TRANSFER_FAILED:** STX or NFT transfer failure.
* **ERR_MINT_FAILED:** Ticket minting operation failed.

### Core Functions

#### **issue-tickets(amount)**

Admin function that increases the number of available tickets, respecting the max supply limit.

#### **buy-ticket()**

Handles the entire purchase process, including availability checks, STX payment transfer, NFT minting, and ownership updates.

#### **transfer-ticket(to, ticket-id)**

Allows a ticket holder to transfer ownership of a specific ticket to another principal, with strict validation.

### Read-Only Functions

* **get-total-tickets:** Returns total issued tickets.
* **get-tickets-sold:** Returns the number of purchased tickets.
* **get-tickets-owned(owner):** Returns how many tickets a principal owns.
* **get-ticket-owner(ticket-id):** Returns the NFT owner of a specific ticket.

## Summary

NFThos delivers a full on-chain ticketing system powered by NFT ownership. It manages controlled issuance, verifiable purchases, and secure transfers while offering complete transparency into ticket supply and ownership states.

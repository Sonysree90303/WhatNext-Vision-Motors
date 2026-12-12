# WhatNext Vision Motors

A Salesforce-based automotive management project designed to improve vehicle ordering and dealer operations.

## Project Overview

WhatNext Vision Motors focuses on streamlining the vehicle ordering process and improving customer experience using Salesforce.

## Key Features

- **Nearest Dealer Suggestion:** Suggests a suitable nearby dealer based on the customer's address.
- **Vehicle Stock Validation:** Prevents vehicle orders when the requested vehicle is out of stock.
- **Bulk Order Processing:** Uses scheduled batch processing to update vehicle order statuses based on stock availability.

## Salesforce Components

### Apex Classes
- `VehicleOrderBatch`
- `VehicleOrderBatchScheduler`
- `VehicleOrderTriggerHandler`

### Apex Trigger
- `VehicleOrderTrigger`

### Custom Objects
- `Vehicle__c`
- `Vehicle_Order__c`
- `Vehicle_Dealer__c`
- `Vehicle_Customer__c`

## Technologies Used

- Salesforce
- Apex
- SOQL
- Salesforce Lightning Platform

## Project Structure

```text
force-app/
└── main/
    └── default/
        ├── classes/
        ├── triggers/
        └── objects/
```

## Purpose

This project demonstrates the use of Salesforce custom objects, Apex triggers, batch Apex, and scheduled Apex to support automotive business operations.

---

**Project:** WhatNext Vision Motors  
**Platform:** Salesforce

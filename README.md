# Drink Shop Database

A relational database designed to support the daily operations of a drink shop. 

## Project Overview

This project manages customers, employees, menu items, orders, payments, and sales. It was developed across six milestones, starting with database design and ending with an integrated master build script.

## Features

- Eight relational tables with primary keys, foreign keys, and data validation constraints.
- Customer order tracking and sales analytics.
- Revenue rankings, cumulative sales, and customer rewards tracking.
- Transactional checkout with row-level locking, rollback, and duplicate payment prevention.
- Free employee drink pricing.
- Automated order status auditing and employee deletion validation.
- Role-based access control and customer data masking.
- Composite secondary indexes and query performance analysis.

## Technologies

- MySQL 8.0+
- MySQL Workbench
- zyBooks MySQL Sandbox
- Git and GitHub

## Repository Structure

| File / Directory | Description |
|---|---|
| `master_build.sql` | Integrated database build script with verification queries. |
| `build/` | Schema, seed data, and database implementation scripts. |
| `queries/` | Business and analytical queries. |
| `tests/` | Database functionality and validation tests. |

## Running the Database

The `master_build.sql` script creates the project tables, populates sample data, installs database objects, configures security, and runs verification queries.

Update the database name to match your testing environment before execution. Administrative privileges are required for certain operations.

**Warning:** Running the master build deletes and recreates the existing project tables.

The master build was tested using MySQL 8 and zyBooks MySQL Sandbox. Administrative privileges are required for certain operations, including trigger and role creation, depending on server configuration. 

## Example Query Results

The following examples use the sample data included in the master build script.

### Drink Revenue Ranking

Ranks drinks by revenue within each category using multi-table joins,
aggregation, and the DENSE_RANK() window function. 

![Drink Revenue Ranking](images/drink_revenue_results.png)

### Daily and Cumulative Revenue

Calculates daily sales and running revenue totals using SQL window functions.

![Daily Revenue](images/daily_revenue_results.png)

### Live Order Tracking

Displays pending customer orders, menu items, and quantities to help
employees track orders that still need to be prepared. 

![Live Order Tracking](images/live_order_tracking_results.png)

## Contributors

- Kerri Jensen
- Rebekah Jensen
- Connie Wilson

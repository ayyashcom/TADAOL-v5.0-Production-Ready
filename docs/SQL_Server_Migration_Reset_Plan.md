# SQL Server Migration Reset Plan

## Overview
This document outlines the sequential steps required to reset migrations and prepare SQL Server for a fresh migration deployment.

## Phase 1: Pre-Reset Preparation
- [ ] **Task 1.1**: Backup Current Database
  - Create a full backup of the production database
  - Store backup files in a secure location with timestamp
  - Verify backup integrity before proceeding

- [ ] **Task 1.2**: Document Current Schema
  - Export current database schema documentation
  - List all existing tables, views, and stored procedures
  - Record any custom configurations or extensions

## Phase 2: Clean Migration Artifacts
- [ ] **Task 2.1**: Remove Migration History
  - Execute: `DROP TABLE [dbo].[__EFMigrationsHistory]`
  - Verify the table has been removed from the database

- [ ] **Task 2.2**: Delete Local Migration Files
  - Navigate to `Migrations` folder in your project
  - Delete all migration files except the initial snapshot
  - Keep `DesignTime` configuration files intact

- [ ] **Task 2.3**: Clear Compiled Artifacts
  - Delete `bin` and `obj` folders from the project
  - Clean solution in Visual Studio

## Phase 3: Database Reset
- [ ] **Task 3.1**: Drop and Recreate Database
  - Connect to SQL Server using Management Studio
  - Execute: `DROP DATABASE [YourDatabaseName]`
  - Create fresh database with same name and settings

- [ ] **Task 3.2**: Verify Database State
  - Confirm database is empty and operational
  - Check database permissions and owner settings

## Phase 4: Rebuild Migrations
- [ ] **Task 4.1**: Add Initial Migration
  - Run: `Add-Migration InitialCreate -Context YourDbContext`
  - Review generated migration file for accuracy

- [ ] **Task 4.2**: Generate Subsequent Migrations
  - Make model changes if needed
  - Run: `Add-Migration MigrationName -Context YourDbContext`
  - Review each migration file before applying

## Phase 5: Apply Migrations
- [ ] **Task 5.1**: Update Database
  - Execute: `Update-Database -Context YourDbContext`
  - Monitor for any errors during application

- [ ] **Task 5.2**: Verify Database Schema
  - Confirm all tables created correctly
  - Validate column types and constraints

## Phase 6: Post-Migration Validation
- [ ] **Task 6.1**: Data Integrity Checks
  - Run database integrity check: `DBCC CHECKDB`
  - Verify no errors in consistency report

- [ ] **Task 6.2**: Application Testing
  - Test database connectivity from application
  - Run unit tests related to data access

- [ ] **Task 6.3**: Documentation Update
  - Update migration documentation
  - Record new schema version and timestamp

## Rollback Procedures
- If issues occur, restore from backup created in Phase 1
- Execute: `Restore-Database` with appropriate backup file
- Document any errors encountered for future reference

## Notes
- Estimated duration: 2-4 hours depending on database size
- Schedule during maintenance window
- Notify team members before starting process
- Have DBA on standby during critical phases
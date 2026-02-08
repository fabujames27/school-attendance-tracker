A blockchain-based system for recording and managing student attendance and academic performance data on the Stacks blockchain. This smart contract provides immutable, transparent, and accessible academic records that can be verified across educational institutions.

## Overview

This contract enables schools to maintain permanent records of student attendance and academic performance on-chain. Each record is timestamically stamped, tamper-proof, and accessible to authorized parties, creating a trustworthy academic history for students.

## Core Features

### Student Management
- Register students with unique identifiers
- Store student profile information
- Track enrollment status and academic level

### Attendance Recording
- Log daily attendance with timestamps
- Record attendance status (present, absent, late, excused)
- Calculate attendance rates and statistics
- Maintain complete attendance history

### Performance Tracking
- Record grades for multiple subjects
- Store assessment scores and feedback
- Track performance trends over time
- Calculate GPAs and academic standing

### Access Control
- Role-based permissions for administrators and teachers
- Student data privacy controls
- Authorized read access for verified parties

### Record Verification
- Immutable academic records
- Cryptographic proof of authenticity
- Cross-institutional record sharing
- Historical data preservation

## Contract Functions

### Administrative Functions
- `register-administrator`: Add authorized school administrators
- `register-teacher`: Add teaching staff with specific permissions
- `enroll-student`: Register new students in the system
- `update-student-info`: Modify student profile data

### Attendance Functions
- `record-attendance`: Log daily attendance for students
- `get-attendance-record`: Retrieve specific attendance entries
- `calculate-attendance-rate`: Compute attendance percentage
- `get-attendance-history`: View complete attendance log

### Performance Functions
- `record-grade`: Enter grades for completed assessments
- `record-subject-performance`: Log subject-specific scores
- `calculate-gpa`: Compute grade point average
- `get-performance-summary`: Retrieve academic performance overview

### Query Functions
- `get-student-profile`: Access student information
- `verify-student-records`: Confirm record authenticity
- `get-academic-standing`: Check current academic status

## Data Structures

### Student Profile
- Student ID (unique identifier)
- Name and basic information
- Enrollment date and status
- Current academic level
- Associated school identifier

### Attendance Record
- Date and timestamp
- Attendance status
- Recording authority
- Optional notes or reasons

### Performance Record
- Subject or course identifier
- Assessment type and date
- Score and grade
- Teacher verification
- Academic period

## Usage

### For Administrators
1. Register as an authorized administrator
2. Enroll students in the system
3. Manage teacher access permissions
4. Generate reports and analytics

### For Teachers
1. Record daily attendance for assigned students
2. Enter grades and assessment scores
3. Add performance notes and feedback
4. View student academic history

### For Verification
1. Query student records using unique identifiers
2. Verify record authenticity through blockchain
3. Access attendance and performance data
4. Generate transcripts and reports

## Technical Requirements

- Clarinet CLI for development and testing
- Stacks blockchain for deployment
- Node.js for testing environment

## Development

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to devnet
clarinet integrate
```

## Security Considerations

- All administrative actions require proper authorization
- Student data includes privacy controls
- Immutable records prevent grade tampering
- Audit trails for all modifications

## Future Enhancements

- Multi-school network support
- Advanced analytics and reporting
- Parent/guardian access portal
- Automated transcript generation
- Integration with existing school systems

## License

MIT License

# AutoWorx Mobile Applications: Setup & Configuration Guide

## 1. Overview
The mobile environment consists of two primary applications built with the **Flutter** framework. These apps communicate with a centralized Django REST API to provide real-time updates to customers and mechanics.

## 2. Key Components
* **Customer Mobile App**: Used by customers to book appointments, track service progress, view invoices, and manage vehicle profiles.
* **Mechanic Mobile App**: A specialized interface for mechanics to view assigned tasks, update task status, and log service reports.

## 3. Configuration & API Integration
The apps interact with the backend via a RESTful model using the following core endpoints:
* **User Management**: `/api/users/` for registration and secure login.
* **Service Tracking**: `/api/services/` and `/api/tasks/` to update vehicle progress in real-time.
* **Car Health**: `/api/carhealth/` to monitor mileage and maintenance needs.
* **Appointments**: `/api/appointments/` for scheduling and status updates.

## 4. Getting Started
1. **Environment**: Install the Flutter SDK and configure your IDE (VS Code or Android Studio).
2. **Backend Connection**: Set the API base URL in your environment configuration to point to the Django REST server.
3. **Authentication**: Implement Role-Based Access Control (RBAC). Ensure the app logic distinguishes between Customer and Mechanic roles to restrict unauthorized features.
4. **Data Handling**: Ensure passwords are never stored in plain text and utilize the secure hashing provided by the backend.

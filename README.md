#  PARCEL — Property Intelligence CRM

> **A modern Real Estate Customer Relationship Management (CRM) platform powered by Supabase.**

PARCEL is a web-based Property Intelligence CRM designed for real estate agencies, brokers, and property investors. It centralizes property management, client relationships, lead tracking, financial monitoring, investment analysis, and market insights into one intuitive dashboard.

---

##  Features

###  Dashboard

* Real-time business overview
* Key Performance Indicators (KPIs)
* Portfolio analytics
* Sales performance visualization
* Interactive charts

### Property Management

* Add, edit, and delete property listings
* Property status management
* City-based organization
* Listing type management
* Property valuation tracking

### Client Management

* Buyer management
* Seller management
* Investor management
* Tenant management
* Client budgets and preferences

###  Lead Pipeline

* Lead qualification
* Sales stages
* Opportunity tracking
* Expected closing dates
* Win/Loss analysis

###  Deal Management

* Transaction records
* Commission calculation
* Closed sales monitoring
* Rental management
* Lease tracking

###  Investment Analysis

* ROI calculations
* Investment portfolio tracking
* Property performance
* Expected vs Actual ROI

###  Financial Management

* Income tracking
* Expense monitoring
* Commission records
* Transaction history
* Financial reports

###  Market Intelligence

* City market data
* Price per square meter
* Growth rates
* Market trends
* Population statistics

###  Reporting

* PDF Report Generation
* Business summaries
* Financial reports
* Investment reports
* Performance analytics

###  Authentication

* Secure Supabase Authentication
* Role-based access control
* Admin & Agent roles
* Row Level Security (RLS)

---

# 🛠 Tech Stack

| Technology       | Purpose               |
| ---------------- | --------------------- |
| HTML5            | Frontend Structure    |
| CSS3             | User Interface        |
| JavaScript (ES6) | Application Logic     |
| Supabase         | Backend & Database    |
| PostgreSQL       | Database              |
| Chart.js         | Data Visualization    |
| jsPDF            | PDF Report Generation |

---

#  Project Structure

```
parcel-crm/
│
├── index.html          # Main application
├── schema.sql          # Supabase Database Schema
├── README.md
│
├── css/
│   └── style.css
│
├── js/
│   └── app.js
│
└── assets/
    ├── images/
    └── icons/
```

---

#  Installation

## 1. Clone the repository

```bash
git clone https://github.com/yourusername/parcel-property-crm.git
```

---

## 2. Open the project

Simply open:

```
index.html
```

or use **Live Server** in Visual Studio Code.

---

## 3. Create a Supabase Project

Create a new project from:

https://supabase.com

---

## 4. Run the SQL Schema

Open:

```
SQL Editor
```

Paste the contents of:

```
schema.sql
```

Run the script.

This creates:

* Profiles
* Cities
* Clients
* Properties
* Leads
* Deals
* Investments
* Financial Transactions

---

## 5. Configure Supabase

Replace these values inside the JavaScript:

```javascript
const SUPABASE_URL = "YOUR_SUPABASE_URL";
const SUPABASE_ANON_KEY = "YOUR_SUPABASE_ANON_KEY";
```

---

## 6. Authentication

Enable:

```
Authentication
→ Email Provider
```

(Optional)

Disable email confirmation during development.

---

## 7. Create your first account

Create an account from the application.

Then promote yourself to administrator:

```sql
UPDATE public.profiles
SET role='admin'
WHERE email='your@email.com';
```

---

#  Database Schema

Main tables:

```
profiles
cities
clients
properties
leads
deals
investments
financial_transactions
```

Authentication is managed by **Supabase Auth**.

---

# Security

* Row Level Security (RLS)
* Role-based permissions
* Secure authentication
* Protected CRUD operations
* Admin and Agent access levels

---

#  Screens

* Login
* Dashboard
* Properties
* Clients
* Leads
* Deals
* Investments
* Financial
* Cities
* ROI Analysis
* Reports

---

#  Future Improvements

* Property image uploads
* Google Maps integration
* Email notifications
* AI-powered property recommendations
* Mobile responsive enhancements
* Dark/Light mode
* Calendar scheduling
* Appointment management
* Document management
* Multi-company support

---

# Developer

**Shane**

Real Estate Virtual Assistant | BS Information Technology Student

---

# License

This project is developed for educational and portfolio purposes.

Feel free to fork, modify, and contribute.

---

# Support

If you found this project helpful, consider giving it a  on GitHub!

It helps others discover the project and supports future development.

---

## Built with  using HTML, JavaScript, PostgreSQL, and Supabase.

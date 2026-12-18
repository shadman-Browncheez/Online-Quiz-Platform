<div align="center">

<img src="assets/banner.svg" alt="Online Quiz Platform" width="100%"/>

<br/>

![PHP](https://img.shields.io/badge/PHP-8.x-777BB4?style=for-the-badge&logo=php&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-MariaDB-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-ES6-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)
![CSS3](https://img.shields.io/badge/CSS3-Custom-1572B6?style=for-the-badge&logo=css3&logoColor=white)
![Architecture](https://img.shields.io/badge/Architecture-MVC-success?style=for-the-badge)

**A full-stack, role-based e-learning and quiz system built with plain PHP (no framework) using a hand-written MVC router.**

[Features](#-features) · [Screenshots](#-screenshots) · [Architecture](#-architecture) · [Database](#-database-design) · [Run it locally](#-getting-started) · [Demo accounts](#-demo-accounts)

</div>

---

## 📖 About

**Online Quiz Platform** lets instructors publish courses and timed quizzes, students enrol and take quizzes with instant scoring, teaching assistants run doubt-clearing sessions, and admins manage everyone from one dashboard.

It was built for the **Web Technologies** course and shows how a complete web app can be organised with a custom **Router → Controller → Model → View** structure, prepared statements and session-based role authentication.

## ✨ Features

<table>
<tr>
<td width="50%" valign="top">

### 🎓 Student
- Register / log in (passwords hashed with `password_hash`)
- Browse and search courses, filter by subject
- Enrol directly or send an approval request
- Course page with materials, announcements and TAs
- Take **timed quizzes**; answers are scored instantly over **AJAX**
- Attempt history, pass rate and leaderboard
- Course **Q&A board** (ask, mark as resolved)
- Book TA **doubt sessions**
- Drop a course (blocked after a graded quiz)
- Profile with photo upload and password change

</td>
<td width="50%" valign="top">

### 👩‍🏫 Instructor
- Create courses (open or approval-based enrolment, seat limit)
- Create graded or practice quizzes with time limit, total and pass marks, and availability window
- Quiz analytics page (course picker for now; per-quiz stats are on the roadmap)
- Profile with department and bio

### 🧑‍💻 Teaching Assistant
- See assigned courses
- Schedule doubt sessions (time, duration, room or meeting link, capacity)

### 🛠️ Admin
- Dashboard with user, course and attempt counts
- Manage users: change role, activate or deactivate
- View all courses (the reports and settings pages are placeholders for now)

</td>
</tr>
</table>

## 📸 Screenshots

| Login | Student dashboard |
|:---:|:---:|
| <img src="screenshots/login.png" width="420"/> | <img src="screenshots/student-dashboard.png" width="420"/> |
| **Browse courses** | **Taking a quiz** |
| <img src="screenshots/browse-courses.png" width="420"/> | <img src="screenshots/take-quiz.png" width="420"/> |
| **Instructor dashboard** | **Create quiz** |
| <img src="screenshots/instructor-dashboard.png" width="420"/> | <img src="screenshots/create-quiz.png" width="420"/> |
| **Admin dashboard** | **Manage users** |
| <img src="screenshots/admin-dashboard.png" width="420"/> | <img src="screenshots/manage-users.png" width="420"/> |

## 🏗️ Architecture

```mermaid
flowchart LR
    B([Browser]) -->|"index.php?url=student/dashboard"| R[core/Router.php]
    R -->|"matches route, e.g. {id}"| C[Controllers<br/>Auth · Student · Instructor · TA · Admin · Api]
    C -->|requireRole| S[(PHP session)]
    C --> M[Models<br/>User · Course · Quiz · Attempt · ...]
    M -->|prepared statements| DB[(MySQL<br/>quizplatform)]
    C --> V[Views<br/>views/role/*.php]
    V --> B
    B -. "AJAX quiz submit" .-> C
```

Every request goes through `index.php`, where the routes for every role are registered. Each controller checks the logged-in user's role in its constructor, and all SQL runs through the shared `Model::query()` helper using **mysqli prepared statements**.

## 🗄️ Database design

```mermaid
erDiagram
    USERS ||--o{ COURSES : teaches
    SUBJECTS ||--o{ COURSES : groups
    USERS ||--o{ ENROLLMENTS : "student"
    COURSES ||--o{ ENROLLMENTS : has
    COURSES ||--o{ COURSE_TAS : "assigned TA"
    COURSES ||--o{ COURSE_MATERIALS : has
    COURSES ||--o{ ANNOUNCEMENTS : has
    COURSES ||--o{ QUIZZES : has
    QUIZZES ||--o{ QUESTIONS : contains
    QUESTIONS ||--o{ OPTIONS : has
    QUIZZES ||--o{ ATTEMPTS : "taken in"
    ATTEMPTS ||--o{ ANSWERS : records
    COURSES ||--o{ QA_QUESTIONS : "Q&A"
    QA_QUESTIONS ||--o{ QA_ANSWERS : has
    COURSES ||--o{ DOUBT_SESSIONS : schedules
    DOUBT_SESSIONS ||--o{ DOUBT_SESSION_BOOKINGS : booked
```

The full schema is in [`database/schema.sql`](database/schema.sql), and sample data is in [`database/seed.sql`](database/seed.sql).

## 📁 Project structure

```
online-quiz-platform/
├── index.php              # Front controller and every route
├── config/database.php    # DB connection settings
├── core/                  # Router, base Controller, base Model
├── controllers/           # Auth, Student, Instructor, Ta, Admin, Api
├── models/                # One class per table
├── views/                 # PHP templates, grouped by role
│   ├── partials/          # Header and footer
│   ├── student/ instructor/ ta/ admin/ auth/
├── assets/css/style.css   # UI styles
├── assets/js/main.js      # Quiz timer, login check, AJAX helpers
├── database/              # schema.sql + seed.sql
└── uploads/               # Profile pictures (created at runtime)
```

## 🚀 Getting started

**Requirements:** PHP 8+, with the `mysqli` extension, and MySQL or MariaDB. The quickest way to get both is **XAMPP**.

```bash
# 1. Clone
git clone https://github.com/shadman-Browncheez/Online-Quiz-Platform.git
cd Online-Quiz-Platform

# 2. Create the database and load the demo data
mysql -u root -p < database/schema.sql
mysql -u root -p quizplatform < database/seed.sql

# 3. Check the credentials in config/database.php (default: root with no password)

# 4. Run it
php -S localhost:8000
```

Then open **http://localhost:8000/index.php?url=login**.

> **Using XAMPP?** Copy the folder into `htdocs/`, import both SQL files in phpMyAdmin, and open `http://localhost/Online-Quiz-Platform/`.

## 🔑 Demo accounts

Every demo account uses the password **`password123`**.

| Role | Email |
|---|---|
| Admin | `admin@quiz.test` |
| Instructor | `instructor@quiz.test` |
| Teaching Assistant | `ta@quiz.test` |
| Student | `student@quiz.test` |

> To register a new admin on the sign-up page you need the admin code, which is set in `AuthController.php`.

## 🧭 Roadmap

- [ ] Question builder UI for adding questions to an existing quiz
- [ ] CSRF tokens on forms
- [ ] Move the admin code and DB credentials into a `.env` file
- [ ] Charts on the analytics and performance pages

## 👥 Team

Built as a university group project for **Web Technologies** at **AIUB**.
README, database schema and screenshots prepared by **[Sadab Shadman](https://github.com/shadman-Browncheez)**.

<div align="center">

⭐ If you found this project useful, consider giving it a star!

</div>

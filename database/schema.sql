-- =====================================================================
--  Online Quiz Platform — MySQL / MariaDB schema
--  Import:  mysql -u root -p < database/schema.sql
-- =====================================================================
CREATE DATABASE IF NOT EXISTS quizplatform CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE quizplatform;

SET FOREIGN_KEY_CHECKS = 0;

CREATE TABLE IF NOT EXISTS users (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(100) NOT NULL,
    email          VARCHAR(150) NOT NULL UNIQUE,
    password_hash  VARCHAR(255) NOT NULL,
    role           ENUM('student','instructor','ta','admin') NOT NULL DEFAULT 'student',
    student_id     VARCHAR(50)  NULL,
    program        VARCHAR(100) NULL,
    department     VARCHAR(100) NULL,
    bio            TEXT         NULL,
    phone          VARCHAR(30)  NULL,
    profile_pic    VARCHAR(255) NULL,
    is_active      TINYINT(1)   NOT NULL DEFAULT 1,
    created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS subjects (
    id    INT AUTO_INCREMENT PRIMARY KEY,
    name  VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS courses (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    instructor_id    INT NOT NULL,
    subject_id       INT NOT NULL,
    title            VARCHAR(200) NOT NULL,
    description      TEXT,
    enrollment_type  ENUM('open','approval') NOT NULL DEFAULT 'open',
    max_students     INT NOT NULL DEFAULT 100,
    status           ENUM('active','inactive','archived') NOT NULL DEFAULT 'active',
    created_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (instructor_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id)    REFERENCES subjects(id)
);

CREATE TABLE IF NOT EXISTS course_tas (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    course_id  INT NOT NULL,
    ta_id      INT NOT NULL,
    UNIQUE KEY uq_course_ta (course_id, ta_id),
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (ta_id)     REFERENCES users(id)   ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS enrollments (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    student_id   INT NOT NULL,
    course_id    INT NOT NULL,
    status       ENUM('active','pending','dropped') NOT NULL DEFAULT 'active',
    enrolled_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(id)   ON DELETE CASCADE,
    FOREIGN KEY (course_id)  REFERENCES courses(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS course_materials (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    course_id      INT NOT NULL,
    title          VARCHAR(200) NOT NULL,
    material_type  VARCHAR(50)  NOT NULL DEFAULT 'pdf',
    file_path      VARCHAR(255) NULL,
    created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS announcements (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    course_id   INT NOT NULL,
    author_id   INT NOT NULL,
    title       VARCHAR(200) NOT NULL,
    body        TEXT,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES users(id)   ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS quizzes (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    course_id           INT NOT NULL,
    created_by          INT NOT NULL,
    title               VARCHAR(200) NOT NULL,
    description         TEXT,
    time_limit_minutes  INT NOT NULL DEFAULT 30,
    total_marks         INT NOT NULL DEFAULT 20,
    pass_mark           INT NOT NULL DEFAULT 10,
    quiz_type           ENUM('graded','practice') NOT NULL DEFAULT 'graded',
    status              ENUM('draft','published','closed') NOT NULL DEFAULT 'draft',
    available_from      DATETIME NULL,
    available_until     DATETIME NULL,
    created_at          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id)  REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS questions (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    quiz_id        INT NOT NULL,
    question_text  TEXT NOT NULL,
    marks          INT NOT NULL DEFAULT 1,
    order_index    INT NOT NULL DEFAULT 0,
    FOREIGN KEY (quiz_id) REFERENCES quizzes(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS options (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    question_id  INT NOT NULL,
    option_text  VARCHAR(500) NOT NULL,
    is_correct   TINYINT(1) NOT NULL DEFAULT 0,
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS attempts (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    quiz_id       INT NOT NULL,
    student_id    INT NOT NULL,
    score         INT NULL,
    started_at    DATETIME NOT NULL,
    completed_at  DATETIME NULL,
    is_graded     TINYINT(1) NOT NULL DEFAULT 0,
    FOREIGN KEY (quiz_id)    REFERENCES quizzes(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES users(id)   ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS answers (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    attempt_id          INT NOT NULL,
    question_id         INT NOT NULL,
    selected_option_id  INT NULL,
    FOREIGN KEY (attempt_id)  REFERENCES attempts(id)  ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS qa_questions (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    course_id    INT NOT NULL,
    student_id   INT NOT NULL,
    title        VARCHAR(200) NOT NULL,
    body         TEXT NOT NULL,
    is_resolved  TINYINT(1) NOT NULL DEFAULT 0,
    created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id)  REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES users(id)   ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS qa_answers (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    qa_question_id  INT NOT NULL,
    author_id       INT NOT NULL,
    body            TEXT NOT NULL,
    is_endorsed     TINYINT(1) NOT NULL DEFAULT 0,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (qa_question_id) REFERENCES qa_questions(id) ON DELETE CASCADE,
    FOREIGN KEY (author_id)      REFERENCES users(id)        ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS doubt_sessions (
    id                INT AUTO_INCREMENT PRIMARY KEY,
    course_id         INT NOT NULL,
    ta_id             INT NOT NULL,
    title             VARCHAR(200) NOT NULL,
    scheduled_at      DATETIME NOT NULL,
    duration_minutes  INT NOT NULL DEFAULT 60,
    location_or_link  VARCHAR(255) NULL,
    max_attendees     INT NOT NULL DEFAULT 10,
    created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (ta_id)     REFERENCES users(id)   ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS doubt_session_bookings (
    id                INT AUTO_INCREMENT PRIMARY KEY,
    doubt_session_id  INT NOT NULL,
    student_id        INT NOT NULL,
    booked_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (doubt_session_id) REFERENCES doubt_sessions(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id)       REFERENCES users(id)          ON DELETE CASCADE
);

SET FOREIGN_KEY_CHECKS = 1;

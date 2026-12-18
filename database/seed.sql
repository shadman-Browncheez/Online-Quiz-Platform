-- =====================================================================
--  Demo data for the Online Quiz Platform
--  All demo accounts use the password:  password123
--  Import AFTER schema.sql:  mysql -u root -p quizplatform < database/seed.sql
-- =====================================================================
USE quizplatform;

INSERT INTO users (id, name, email, password_hash, role, student_id, program, department, bio) VALUES
 (1, 'Admin User',      'admin@quiz.test',      '$2y$10$EcRkWSUBlbVeK2oT5TlCj.BFqi95gNq8IHxRmwxXsGxntRKxEye.C', 'admin',      NULL,      NULL,      NULL,  NULL),
 (2, 'Dr. Rahman',      'instructor@quiz.test', '$2y$10$EcRkWSUBlbVeK2oT5TlCj.BFqi95gNq8IHxRmwxXsGxntRKxEye.C', 'instructor', NULL,      NULL,      'CSE', 'Teaches web technologies and databases.'),
 (3, 'Nadia (TA)',      'ta@quiz.test',         '$2y$10$EcRkWSUBlbVeK2oT5TlCj.BFqi95gNq8IHxRmwxXsGxntRKxEye.C', 'ta',         NULL,      NULL,      'CSE', NULL),
 (4, 'Demo Student',    'student@quiz.test',    '$2y$10$EcRkWSUBlbVeK2oT5TlCj.BFqi95gNq8IHxRmwxXsGxntRKxEye.C', 'student',    'S-1001',  'BSc CSE', NULL,  NULL),
 (5, 'Rafi Ahmed',      'rafi@quiz.test',       '$2y$10$EcRkWSUBlbVeK2oT5TlCj.BFqi95gNq8IHxRmwxXsGxntRKxEye.C', 'student',    'S-1002',  'BSc CSE', NULL,  NULL),
 (6, 'Tania Islam',     'tania@quiz.test',      '$2y$10$EcRkWSUBlbVeK2oT5TlCj.BFqi95gNq8IHxRmwxXsGxntRKxEye.C', 'student',    'S-1003',  'BSc CSE', NULL,  NULL);

INSERT INTO subjects (id, name) VALUES (1,'Web Technologies'),(2,'Databases'),(3,'Programming');

INSERT INTO courses (id, instructor_id, subject_id, title, description, enrollment_type, max_students, status) VALUES
 (1, 2, 1, 'Introduction to Web Technologies', 'HTML, CSS, JavaScript and PHP fundamentals with hands-on labs.', 'open', 60, 'active'),
 (2, 2, 2, 'Database Management Systems',      'Relational modelling, SQL, normalization and transactions.',     'open', 50, 'active'),
 (3, 2, 3, 'Object Oriented Programming',      'Classes, inheritance, polymorphism and design basics.',         'approval', 40, 'active');

INSERT INTO course_tas (course_id, ta_id) VALUES (1,3),(2,3);

INSERT INTO enrollments (student_id, course_id, status) VALUES
 (4,1,'active'),(4,2,'active'),(5,1,'active'),(6,1,'active'),(5,2,'active');

INSERT INTO course_materials (course_id, title, material_type, file_path) VALUES
 (1,'Week 1 - HTML Basics','pdf','#'),(1,'Week 2 - CSS Layouts','slides','#');

INSERT INTO announcements (course_id, author_id, title, body) VALUES
 (1,2,'Welcome to the course!','Quiz 1 is now open. Good luck everyone.');

INSERT INTO quizzes (id, course_id, created_by, title, description, time_limit_minutes, total_marks, pass_mark, quiz_type, status, available_from, available_until) VALUES
 (1,1,2,'Quiz 1: HTML & CSS','Basics of markup and styling',10,3,2,'graded','published',NOW() - INTERVAL 1 DAY, NOW() + INTERVAL 90 DAY),
 (2,2,2,'Quiz 1: SQL Basics','SELECT, WHERE and JOIN',10,2,1,'practice','published',NOW() - INTERVAL 1 DAY, NOW() + INTERVAL 90 DAY);

INSERT INTO questions (id, quiz_id, question_text, marks, order_index) VALUES
 (1,1,'What does HTML stand for?',1,1),
 (2,1,'Which CSS property changes the text colour?',1,2),
 (3,1,'Which tag creates a hyperlink?',1,3),
 (4,2,'Which keyword filters rows in SQL?',1,1),
 (5,2,'Which JOIN returns only matching rows?',1,2);

INSERT INTO options (question_id, option_text, is_correct) VALUES
 (1,'HyperText Markup Language',1),(1,'High Tech Modern Language',0),(1,'Hyperlink Text Mark Language',0),
 (2,'font-style',0),(2,'color',1),(2,'text-colour',0),
 (3,'<link>',0),(3,'<a>',1),(3,'<href>',0),
 (4,'WHERE',1),(4,'ORDER BY',0),(4,'GROUP',0),
 (5,'LEFT JOIN',0),(5,'INNER JOIN',1),(5,'FULL JOIN',0);

INSERT INTO attempts (quiz_id, student_id, score, started_at, completed_at, is_graded) VALUES
 (1,4,3,NOW() - INTERVAL 2 HOUR, NOW() - INTERVAL 2 HOUR + INTERVAL 6 MINUTE,1),
 (1,5,2,NOW() - INTERVAL 3 HOUR, NOW() - INTERVAL 3 HOUR + INTERVAL 8 MINUTE,1),
 (1,6,1,NOW() - INTERVAL 4 HOUR, NOW() - INTERVAL 4 HOUR + INTERVAL 9 MINUTE,1);

INSERT INTO qa_questions (course_id, student_id, title, body) VALUES
 (1,4,'Difference between div and span?','When should I use a block element vs an inline one?');
INSERT INTO qa_answers (qa_question_id, author_id, body, is_endorsed) VALUES
 (1,3,'div is block-level, span is inline. Use span inside text.',1);

INSERT INTO doubt_sessions (course_id, ta_id, title, scheduled_at, duration_minutes, location_or_link, max_attendees) VALUES
 (1,3,'CSS Flexbox help session',NOW() + INTERVAL 2 DAY,60,'Room 402 / Google Meet',15);

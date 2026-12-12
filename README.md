# Grade Keeping System

CS403 Engineering Advanced Web Applications - Final Project
Juna P.

Live app: https://final-project-4ow1.onrender.com/

This report contains the project discussion (sections 1 to 4), the database ER diagram (section 5) and the project documentation (sections 6 to 10).


## 1. Introduction

The goal of the project was to build a prototype of a grade keeping system for a single instructor. The instructor can manage courses, students, the assessment items of each course and the grades of the students. Students can log in and see their grades and the overall grade for each course, but they cannot change anything. Visitors who are not logged in can see the courses of the last five semesters on the welcome page.

The application is built with Ruby on Rails 8.1 and ERB templates. It uses SQLite in development and PostgreSQL in production, and it is deployed on Render.

The app runs on Render's free plan, so the server goes to sleep after around 15 minutes without visitors. Because of this, the first page load can take up to a minute.

To try it, the seeded accounts below can be used. All of them have the password Password1.

| Role | Email |
|---|---|
| Instructor | instructor@test.com |
| Instructor | maria.rossi@test.com |
| Student | test.student@test.com |
| Student | ana.hoxha@test.com (the other students are in db/seeds.rb) |


## 2. Design and implementation

### 2.1 Users and roles

Instructors and students are saved in the same users table, with a role column that is either "instructor" or "student". I chose this because the brief says the email must be unique over all students and the instructor. With one table this is a single uniqueness validation, and there is only one login page for everyone. It would also be easy to add other roles later if the system grows into a full registry system.

### 2.2 Login and access control

I wrote the login myself instead of using a generator or a gem like Devise, so that it stays simple and easy to follow. Passwords are stored encrypted with has_secure_password (bcrypt), and after login the user id is saved in the session.

ApplicationController has a before_action called require_login that runs before every page. If nobody is logged in, the user is sent to the login page, so typing a URL directly does not work. Only the welcome page and the login page skip this check. There are also require_instructor and require_student, which stop a student from opening instructor pages and the other way around. After login, the instructor is sent to the instructor main page and the student to the student main page. Logging out always goes back to the welcome page.

### 2.3 Routes

The routes follow the way the data is connected. The students registered in a course are under /courses/:id/enrollments and the assessment items under /courses/:id/assessment_items. Grades are under /enrollments/:id/grades, because an enrollment already means "this student in this course", which is exactly what a grade belongs to.

### 2.4 Keeping the code DRY

The validations and calculations are all in the models, so the web pages and the API use the same code and the same rules. The main methods are:

- Enrollment#overall_grade calculates the weighted average of a student in a course. It is used on the instructor grades page, on the student pages and in the transcript API.
- User#transcript returns the courses of a student grouped by semester, for the transcript API.
- Course#statistics returns count, min, max, mean and standard deviation for the statistics popup.
- Course.semester_order turns a semester like "Fall 2026" into a number (20263), so that semesters can be sorted by date.

Because of this, a student created through the API has to follow the same validations as one created from the website.

### 2.5 API

The API returns JSON and uses HTTP Basic authentication, which means every request sends the email and password of the user. The website uses the session cookie, but an API is called by other programs and not by a browser, so this was the simplest option. The password is checked with the same authenticate method used by the login page. All API controllers inherit from Api::BaseController, so the authentication is written only once.

### 2.6 Welcome page

The welcome page lists the courses of the last five semesters with the number of enrolled students. The semester dropdown filters the table directly in the browser with a small JavaScript function. Every row has a data-semester attribute, and the rows that don't match the selected semester are hidden without reloading the page. The Statistics link opens a popup made with the HTML dialog element. The course code links to the class roster, which requires login.

### 2.7 Styling

I used Simple CSS as a base and added my own CSS on top of it in app/assets/stylesheets/application.css. It has an olive and burgundy colour scheme, a header with a menu that changes depending on who is logged in, course cards and a layout that also works on phones. It follows the light or dark mode of the computer. The header always shows "Logged as student/instructor: Name Surname, click here to logout" or "Not logged in.", as the brief asks.


## 3. Assumptions

A few points in the brief could be read in more than one way, so I had to make some decisions.

The course code is unique within a semester and not across the whole table. The brief says the code is unique, but it also shows courses per semester and the Submit Grade API identifies a course by its code and its semester. This only makes sense if the same course, for example CS101, can be offered in different semesters.

The semester has a fixed format, Spr YYYY, Sum YYYY or Fall YYYY (for example Fall 2026). The brief limits the semester to 10 characters and "Spring 2026" has 11, so Spring and Summer are shortened. A fixed format was also needed to sort the semesters and find the last five.

The statistics in the popup are calculated on the overall grades of the students in the course, not on every single grade, because I think this is more useful for the instructor.

The weights of the assessment items cannot go over 100% in total. Since the instructor adds the items one at a time, the total can be below 100% for a while, and the assessment items page shows a warning until it reaches 100%. Weights are entered as decimals between 0 and 1 (0.25 = 25%) and shown as percentages.

Grades can go up to 120, as written in the brief, for example for bonus points.

Submit Grade creates a grade if it doesn't exist yet and updates it if it does. Every entry in the list is handled on its own, and the response says which entries were saved and which failed and why, so one wrong entry does not cancel the others.


## 4. Deployment

The application is deployed on Render with a PostgreSQL database. The database address is read from the DATABASE_URL environment variable and the Rails master key from RAILS_MASTER_KEY, so no passwords are saved in the code.

Rails 8 comes with Solid Cache, Solid Queue and Solid Cable, and each of them expects its own database. The project doesn't use caching, background jobs or websockets, so I removed these gems. This way production only needs one PostgreSQL database.

Free PostgreSQL databases on Render expire 30 days after they are created, so the live app will only work for that period unless the database is upgraded.

Some parts took longer than expected. Setting up Rails on Windows with Ruby 4.0 needed the MSYS2 build tools for the rbs gem, and the fiddle gem had to be added to the Gemfile for the Rails console to work. During the deployment I had to add the Linux platform to Gemfile.lock, because it was first created on Windows. I also had to remove the Solid gems, because Solid Cache was looking for a database that did not exist.


## 5. Database ER diagram

```mermaid
erDiagram
    USERS ||--o{ ENROLLMENTS : "is registered in"
    COURSES ||--o{ ENROLLMENTS : "has"
    COURSES ||--o{ ASSESSMENT_ITEMS : "has"
    ENROLLMENTS ||--o{ GRADES : "has"
    ASSESSMENT_ITEMS ||--o{ GRADES : "is graded in"

    USERS {
        integer id PK
        string name
        string surname
        string email
        string password_digest
        string role
    }
    COURSES {
        integer id PK
        string code
        string name
        string semester
        text catalog_data
    }
    ENROLLMENTS {
        integer id PK
        integer user_id FK
        integer course_id FK
    }
    ASSESSMENT_ITEMS {
        integer id PK
        integer course_id FK
        string title
        float weight
    }
    GRADES {
        integer id PK
        integer enrollment_id FK
        integer assessment_item_id FK
        integer score
    }
```

The users table holds both instructors and students, and the password is stored encrypted in password_digest. Courses are the courses offered in each semester. Enrollments connect a student to a course, and a student can be in the same course only once. Assessment items belong to a course and have a weight, for example Midterm 0.25. Grades connect an enrollment to an assessment item and hold the score, and there can be only one grade per item for each student.

All tables also have created_at and updated_at. When a course or a student is deleted, the related enrollments and grades are deleted as well (dependent: :destroy).


## 6. How to run the project

Clone the repository and open a terminal in the project folder. The production group in the Gemfile only contains pg, which is not needed locally, so it can be skipped:

```bash
bundle config set --local without production
bundle install
```

Then create the database, add the sample data and start the server:

```bash
ruby bin/rails db:prepare
ruby bin/rails db:seed
ruby bin/rails server
```

The app is then available at http://localhost:3000.


## 7. Pages

| URL | Who can open it | Description |
|---|---|---|
| / or /welcome | everyone | courses of the last five semesters, semester filter and statistics |
| /login | everyone | login form |
| /instructor | instructor | main page with links to personal info, courses, students and welcome |
| /profile/edit | instructor | change name, surname, email and password |
| /courses | instructor | list of courses, create, view, edit and delete |
| /courses/:id/enrollments | instructor | students registered in a course, add and remove |
| /courses/:id/assessment_items | instructor | assessment items of a course with the total weight |
| /enrollments/:id/grades | instructor | grades of one student in one course, add, edit and delete |
| /students | instructor | list of students, create, edit and delete |
| /student | student | registered courses with the overall grade |
| /student/grades/:id | student | grades in one course |


## 8. API

All requests need HTTP Basic authentication with the email and password of a user, and all responses are in JSON. Example requests for every endpoint are in api_test.http, which can be run from the HTTP client in RubyMine.

| Method | URL | Who | Description |
|---|---|---|---|
| GET | /api/students | instructor | list of all students |
| GET | /api/students/:id | instructor | one student |
| POST | /api/students | instructor | create a student |
| PATCH | /api/students/:id | instructor | update a student |
| DELETE | /api/students/:id | instructor | delete a student |
| GET | /api/students/:id/transcript | instructor, or the student himself/herself | transcript grouped by semester |
| POST | /api/grades | instructor | submit a list of grades |

To create or update a student, the body looks like this:

```json
{
  "student": { "name": "Ana", "surname": "Hoxha", "email": "ana.hoxha@test.com", "password": "Password1" }
}
```

The transcript takes the student id in the URL and optionally a start and end semester, for example /api/students/7/transcript?start_semester=Spr%202025&end_semester=Fall%202025. The response looks like this:

```json
{
  "student": { "id": 7, "name": "Test", "surname": "Student", "email": "test.student@test.com" },
  "semesters": [
    {
      "semester": "Spr 2025",
      "courses": [
        { "code": "CS102", "name": "Object Oriented Programming", "overall_grade": 78.7 }
      ]
    }
  ]
}
```

To submit grades, the body is a list of entries:

```json
{
  "grades": [
    { "student_id": 7, "course_code": "CS403", "semester": "Fall 2026", "assessment_title": "Midterm", "grade": 95 }
  ]
}
```

The response repeats every entry with a status, either "saved" or "error", and a message such as "Course not found", "Student is not registered in this course" or "Score must be less than or equal to 120".

The API uses these status codes: 200 when everything is fine, 201 when a student is created, 401 when the email or password is wrong or missing, 403 when the user is not allowed (for example a student calling an instructor endpoint), 404 when the student doesn't exist and 422 when the data doesn't pass the validations. In that last case the errors are returned as a list.


## 9. Validations

For instructors and students, name, surname, email and password are required. Name and surname can be at most 30 characters each and 50 together. The email is checked with a regular expression and has to be unique over all users. The password needs at least 8 characters, with at least one uppercase letter, one lowercase letter and one number.

For courses, code, name and semester are required. The code has to be 5 or 6 characters and unique within the semester, the name at most 50 characters, the semester at most 10 characters in the format described in section 3, and the catalog data at most 500 characters.

For assessment items, title and weight are required. The title can be at most 30 characters and has to be unique within the course. The weight is a number between 0 and 1, and all the weights of a course together cannot be more than 1.

For grades, the score is required and has to be a whole number between 0 and 120. A student can have only one grade for each assessment item, and the assessment item has to belong to the same course as the enrollment.

When something is not valid, the page shows the error messages above the form, and the API returns them in the response.


## 10. Seed data

The file db/seeds.rb creates 2 instructors, 11 students and 10 courses spread over 6 semesters. Since there are 6 semesters, the welcome page also shows that only the last five are listed. Every course gets three assessment items (Midterm 30%, Project 30%, Final Exam 40%) and four random students, and each of them gets a grade for every item, which makes 120 grades in total.
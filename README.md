# 🎓 Student Manager — Full Stack

A modern **Student Management System** built with **Vue.js**, **Ruby/Sinatra**, and **PostgreSQL**. The application provides a clean frontend for managing students and a RESTful Ruby backend for handling data, validation, search, filtering, and statistics.

---

## ✨ Features

### 👨‍🎓 Student Management

* Create new students
* View all students
* View individual student details
* Update student information
* Delete students
* Automatic grade calculation

### 🔎 Search & Filtering

* Search students by name
* Filter students by course
* Case-insensitive search and filtering

### 📊 Statistics

* Total number of students
* Average marks
* Top-performing student

### 🛡️ Validation

The backend validates:

* Student name is required
* Age must be a positive integer
* Marks must be between `0–100`
* Email addresses must be unique

### 🌐 API

* RESTful API architecture
* JSON request/response format
* CORS support for the Vue.js frontend
* Proper HTTP status codes and error responses

---

## 🛠️ Tech Stack

| Layer        | Technology     |
| ------------ | -------------- |
| 🎨 Frontend  | Vue.js         |
| ⚙️ Backend   | Ruby + Sinatra |
| 🗄️ Database | PostgreSQL     |
| 🔗 ORM       | ActiveRecord   |
| 🚀 Server    | Sinatra        |
| 🌐 API       | REST / JSON    |
| 🔐 CORS      | Rack::CORS     |

---

## 📁 Project Structure

```text
Student-Manager-Full-Stack/
│
├── frontend/
│   └── Vue.js application
│
├── backend/
│   ├── app.rb
│   ├── Gemfile
│   └── ...
│
└── README.md
```

---

# 🚀 Backend Setup

## 1. Clone the repository

```bash
git clone <your-repository-url>
cd Student-Manager-Full-Stack
```

## 2. Go to the backend

```bash
cd backend
```

## 3. Install dependencies

Make sure Ruby and PostgreSQL are installed, then run:

```bash
bundle install
```

Required Ruby gems include:

```ruby
gem "sinatra"
gem "sinatra-contrib"
gem "activerecord"
gem "pg"
gem "rack-cors"
```

## 4. Configure PostgreSQL

The backend connects to PostgreSQL using ActiveRecord.

Update your database configuration according to your local PostgreSQL setup:

```ruby
ActiveRecord::Base.establish_connection(
  adapter:  "postgresql",
  username: "your_username",
  password: "your_password",
  database: "your_database"
)
```

Make sure the required `students` table exists with columns similar to:

```text
id
name
email
age
college
course
marks
created_at
updated_at
```

## 5. Start the backend

```bash
ruby app.rb
```

The API should be available at:

```text
http://localhost:4567
```

---

# 🔌 API Endpoints

## 🏠 API Status

```http
GET /
```

Returns the API status.

### Response

```json
{
  "message": "Student Manager API is running!",
  "database": "postgres"
}
```

---

## 👥 Get All Students

```http
GET /api/students
```

Returns all students ordered by ID.

---

## 👤 Get Student

```http
GET /api/students/:id
```

Example:

```http
GET /api/students/1
```

---

## ➕ Create Student

```http
POST /api/students
```

### Request Body

```json
{
  "name": "Aman Kumar",
  "email": "aman@example.com",
  "age": 21,
  "college": "ABC College",
  "course": "Ruby",
  "marks": 87
}
```

### Response

```json
{
  "message": "Student created successfully!",
  "student": {
    "id": 1,
    "name": "Aman Kumar",
    "email": "aman@example.com",
    "age": 21,
    "college": "ABC College",
    "course": "Ruby",
    "marks": 87,
    "grade": "A"
  }
}
```

---

## ✏️ Update Student

```http
PUT /api/students/:id
```

Example:

```http
PUT /api/students/1
```

### Request Body

```json
{
  "marks": 92,
  "course": "Ruby on Rails"
}
```

---

## 🗑️ Delete Student

```http
DELETE /api/students/:id
```

Example:

```http
DELETE /api/students/1
```

---

# 🔎 Search

Search students by name:

```http
GET /api/students/search?name=aman
```

The search is **case-insensitive** and matches partial names.

---

# 🎯 Filter by Course

```http
GET /api/students/filter?course=ruby
```

Returns students enrolled in the specified course.

---

# 📊 Student Statistics

```http
GET /api/students/stats
```

Example response:

```json
{
  "total": 25,
  "average": 78.64,
  "top_student": {
    "id": 8,
    "name": "Rahul",
    "marks": 98,
    "grade": "A"
  }
}
```

---

# 🏆 Grade System

Student grades are calculated automatically from marks:

|  Marks | Grade |
| -----: | :---: |
| 85–100 |  🟢 A |
|  60–84 |  🔵 B |
|  35–59 |  🟡 C |
|   0–34 |  🔴 F |

---

# 🔄 Frontend ↔ Backend

The Vue.js frontend communicates with the Ruby API through HTTP requests.

```text
┌─────────────────────┐
│     Vue.js UI       │
│                     │
│ Students / Search   │
│ Forms / Statistics  │
└──────────┬──────────┘
           │
           │ HTTP / JSON
           ▼
┌─────────────────────┐
│   Ruby + Sinatra    │
│                     │
│ REST API / Logic    │
│ Validation / CORS   │
└──────────┬──────────┘
           │
           │ ActiveRecord
           ▼
┌─────────────────────┐
│    PostgreSQL       │
│                     │
│      Students       │
└─────────────────────┘
```

CORS is configured to allow the Vue development server:

```text
http://localhost:5173
```

---

# 🧪 Example API Flow

```text
Vue.js
   │
   │ POST /api/students
   ▼
Sinatra API
   │
   │ ActiveRecord
   ▼
PostgreSQL
   │
   │ Student saved
   ▼
Sinatra API
   │
   │ JSON response
   ▼
Vue.js
```

---

# ⚠️ Error Handling

The API uses appropriate HTTP status codes:

| Status | Meaning                 |
| -----: | ----------------------- |
|  `200` | Request successful      |
|  `201` | Student created         |
|  `404` | Student/route not found |
|  `422` | Validation failed       |
|  `500` | Server/database error   |

Example validation response:

```json
{
  "error": "Failed to create student.",
  "errors": [
    "Name can't be blank",
    "Marks must be less than or equal to 100"
  ]
}
```

---

# 🔮 Future Improvements

* 🔐 User authentication
* 👥 Role-based access control
* 📄 Pagination
* 📈 More detailed analytics
* 🖼️ Student profile images
* 📤 Export students to CSV/PDF
* 🧪 Automated API tests
* 🐳 Docker support
* ☁️ Production deployment configuration
* 🔑 Environment-based database configuration

---

# 👨‍💻 Development

This project is designed to demonstrate a complete full-stack architecture where:

**Vue.js** handles the user interface,
**Ruby/Sinatra** handles the REST API and business logic, and
**PostgreSQL** handles persistent data storage.

---

## ⭐ If you like this project

Give the repository a ⭐ and feel free to explore, improve, and contribute!

**Built with ❤️ using Vue.js + Ruby + PostgreSQL**

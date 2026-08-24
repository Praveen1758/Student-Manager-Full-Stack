require "sinatra"
require "sinatra/json"
require "active_record"
require "pg"
require "rack/cors"

# ============================================================
# CORS
# Allows Vue frontend to communicate with Ruby backend
# ============================================================

use Rack::Cors do
  allow do
    origins "http://localhost:5173"

    resource "*",
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options]
  end
end

# ============================================================
# DATABASE CONNECTION
# ============================================================

begin
  ActiveRecord::Base.establish_connection(
    adapter:  "postgresql",
    username: "gs",
    password: nil,
    database: "postgres"
  )

  ActiveRecord::Base.connection.execute("SELECT 1")

  puts "Connected to PostgreSQL successfully!"

rescue => e
  puts "Database connection failed!"
  puts e.message
  exit
end

# ============================================================
# STUDENT MODEL
# ============================================================

class Student < ActiveRecord::Base

  validates :name, presence: true

  validates :age,
            numericality: {
              only_integer: true,
              greater_than: 0
            },
            allow_nil: true

  validates :marks,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 0,
              less_than_or_equal_to: 100
            },
            allow_nil: true

  validates :email,
            uniqueness: true,
            allow_blank: true

  def grade
    case marks
    when 85..100
      "A"
    when 60..84
      "B"
    when 35..59
      "C"
    else
      "F"
    end
  end

  def as_json(options = {})
    {
      id: id,
      name: name,
      email: email,
      age: age,
      college: college,
      course: course,
      marks: marks,
      grade: grade,
      created_at: created_at,
      updated_at: updated_at
    }
  end
end

# ============================================================
# HELPER METHODS
# ============================================================

def student_json(student)
  {
    id: student.id,
    name: student.name,
    email: student.email,
    age: student.age,
    college: student.college,
    course: student.course,
    marks: student.marks,
    grade: student.grade,
    created_at: student.created_at,
    updated_at: student.updated_at
  }
end

def request_body
  request.body.rewind
  body = request.body.read

  return {} if body.empty?

  JSON.parse(body)
rescue JSON::ParserError
  {}
end

# ============================================================
# HOME / TEST ROUTE
# ============================================================

get "/" do
  json(
    message: "Student Manager API is running!",
    database: "postgres"
  )
end

# ============================================================
# GET ALL STUDENTS
# GET /api/students
# ============================================================

get "/api/students" do
  students = Student.order(:id)

  json students.map { |student| student_json(student) }
end

# ============================================================
# GET ONE STUDENT
# GET /api/students/:id
# ============================================================

get "/api/students/:id" do
  student = Student.find_by(id: params[:id])

  unless student
    status 404

    return json(
      error: "Student not found."
    )
  end

  json student_json(student)
end

# ============================================================
# CREATE STUDENT
# POST /api/students
# ============================================================

post "/api/students" do

  data = request_body

  student = Student.new(
    name: data["name"],
    email: data["email"],
    age: data["age"],
    college: data["college"],
    course: data["course"],
    marks: data["marks"]
  )

  if student.save

    status 201

    json(
      message: "Student created successfully!",
      student: student_json(student)
    )

  else

    status 422

    json(
      error: "Failed to create student.",
      errors: student.errors.full_messages
    )

  end

rescue => e

  status 500

  json(
    error: e.message
  )

end

# ============================================================
# UPDATE STUDENT
# PUT /api/students/:id
# ============================================================

put "/api/students/:id" do

  student = Student.find_by(id: params[:id])

  unless student

    status 404

    return json(
      error: "Student not found."
    )

  end

  data = request_body

  student.name = data["name"] if data.key?("name")
  student.email = data["email"] if data.key?("email")
  student.age = data["age"] if data.key?("age")
  student.college = data["college"] if data.key?("college")
  student.course = data["course"] if data.key?("course")
  student.marks = data["marks"] if data.key?("marks")

  if student.save

    json(
      message: "Student updated successfully!",
      student: student_json(student)
    )

  else

    status 422

    json(
      error: "Failed to update student.",
      errors: student.errors.full_messages
    )

  end

rescue => e

  status 500

  json(
    error: e.message
  )

end

# ============================================================
# DELETE STUDENT
# DELETE /api/students/:id
# ============================================================

delete "/api/students/:id" do

  student = Student.find_by(id: params[:id])

  unless student

    status 404

    return json(
      error: "Student not found."
    )

  end

  student.destroy

  json(
    message: "Student deleted successfully!",
    student_id: student.id
  )

rescue => e

  status 500

  json(
    error: e.message
  )

end

# ============================================================
# SEARCH STUDENTS
# GET /api/students/search?name=aman
# ============================================================

get "/api/students/search" do

  term = params[:name].to_s.strip.downcase

  students = Student
    .where("LOWER(name) LIKE ?", "%#{term}%")
    .order(:id)

  json students.map { |student| student_json(student) }

end

# ============================================================
# FILTER BY COURSE
# GET /api/students/filter?course=ruby
# ============================================================

get "/api/students/filter" do

  course = params[:course].to_s.strip.downcase

  students = Student
    .where("LOWER(course) = ?", course)
    .order(:id)

  json students.map { |student| student_json(student) }

end

# ============================================================
# STATISTICS
# GET /api/students/stats
# ============================================================

get "/api/students/stats" do

  total = Student.count

  if total == 0

    return json(
      total: 0,
      average: 0,
      top_student: nil
    )

  end

  average = Student.average(:marks)

  top = Student
    .where.not(marks: nil)
    .order(marks: :desc)
    .first

  json(
    total: total,
    average: average.to_f.round(2),
    top_student: top ? student_json(top) : nil
  )

end

# ============================================================
# ERROR HANDLING
# ============================================================

not_found do

  json(
    error: "Route not found."
  )

end
require "active_record"
require "pg"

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
# DATABASE SCHEMA
# ============================================================

ActiveRecord::Schema.define do

  unless connection.table_exists?(:students)
    create_table :students do |t|
      t.string  :name, null: false
      t.string  :email
      t.integer :age
      t.string  :college
      t.string  :course
      t.integer :marks

      t.timestamps
    end

    puts "Students table created!"
  else

    # Add missing columns if your old table already exists

    unless connection.column_exists?(:students, :college)
      add_column :students, :college, :string
    end

    unless connection.column_exists?(:students, :course)
      add_column :students, :course, :string
    end

    unless connection.column_exists?(:students, :marks)
      add_column :students, :marks, :integer
    end
  end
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
end


# ============================================================
# STUDENT MANAGER
# ============================================================

class StudentManager

  # ----------------------------------------------------------
  # ADD STUDENT
  # ----------------------------------------------------------

  def add_student

    puts "\n--- Add Student ---"

    name = ask("Name: ")
    email = ask("Email: ")
    age = ask("Age: ").to_i
    college = ask("College: ")
    course = ask("Course: ")
    marks = ask("Marks (0-100): ").to_i

    student = Student.new(
      name: name,
      email: email,
      age: age,
      college: college,
      course: course,
      marks: marks
    )

    if student.save
      puts "\nStudent added successfully!"
      puts "ID: #{student.id}"
    else
      puts "\nFailed to add student!"
      puts student.errors.full_messages
    end

  rescue => e
    puts "\nError: #{e.message}"
  end


  # ----------------------------------------------------------
  # LIST STUDENTS
  # ----------------------------------------------------------

  def list_students

    puts "\n--- All Students ---"

    students = Student.order(:id)

    if students.empty?
      puts "No student records found."
      return
    end

    students.each do |student|
      print_student(student)
    end

  rescue => e
    puts "Error: #{e.message}"
  end


  # ----------------------------------------------------------
  # FIND STUDENT
  # ----------------------------------------------------------

  def find_student

    puts "\n--- Find Student ---"

    id = ask("Enter Student ID: ").to_i

    student = Student.find_by(id: id)

    if student
      print_student(student)
    else
      puts "Student not found."
    end

  rescue => e
    puts "Error: #{e.message}"
  end


  # ----------------------------------------------------------
  # UPDATE STUDENT
  # ----------------------------------------------------------

  def update_student

    puts "\n--- Update Student ---"

    id = ask("Enter Student ID: ").to_i

    student = Student.find_by(id: id)

    unless student
      puts "Student not found."
      return
    end

    puts "\nPress Enter to keep the existing value."

    name = ask("Name (#{student.name}): ")
    email = ask("Email (#{student.email}): ")
    age = ask("Age (#{student.age}): ")
    college = ask("College (#{student.college}): ")
    course = ask("Course (#{student.course}): ")
    marks = ask("Marks (#{student.marks}): ")

    student.name = name unless name.empty?
    student.email = email unless email.empty?
    student.age = age.to_i unless age.empty?
    student.college = college unless college.empty?
    student.course = course unless course.empty?
    student.marks = marks.to_i unless marks.empty?

    if student.save
      puts "\nStudent updated successfully!"
    else
      puts "\nUpdate failed!"
      puts student.errors.full_messages
    end

  rescue => e
    puts "Error: #{e.message}"
  end


  # ----------------------------------------------------------
  # DELETE STUDENT
  # ----------------------------------------------------------

  def delete_student

    puts "\n--- Delete Student ---"

    id = ask("Enter Student ID: ").to_i

    student = Student.find_by(id: id)

    unless student
      puts "Student not found."
      return
    end

    print_student(student)

    confirm = ask("Are you sure you want to delete this student? (y/n): ")

    if confirm.downcase == "y"

      if student.destroy
        puts "Student deleted successfully!"
      else
        puts "Failed to delete student."
      end

    else
      puts "Delete cancelled."
    end

  rescue => e
    puts "Error: #{e.message}"
  end


  # ----------------------------------------------------------
  # SEARCH STUDENT BY NAME
  # ----------------------------------------------------------

  def search_student

    puts "\n--- Search Student ---"

    term = ask("Enter name to search: ")

    students = Student
                .where("LOWER(name) LIKE ?", "%#{term.downcase}%")
                .order(:id)

    if students.empty?
      puts "No students found."
      return
    end

    students.each do |student|
      print_student(student)
    end

  rescue => e
    puts "Error: #{e.message}"
  end


  # ----------------------------------------------------------
  # FILTER BY COURSE
  # ----------------------------------------------------------

  def filter_student

    puts "\n--- Filter By Course ---"

    course = ask("Enter course: ")

    students = Student
                .where("LOWER(course) = ?", course.downcase)
                .order(:id)

    if students.empty?
      puts "No students found for this course."
      return
    end

    students.each do |student|
      print_student(student)
    end

  rescue => e
    puts "Error: #{e.message}"
  end


  # ----------------------------------------------------------
  # STATISTICS
  # ----------------------------------------------------------

  def stats

    puts "\n--- Student Statistics ---"

    total = Student.count

    if total == 0
      puts "No student data."
      return
    end

    average = Student.average(:marks)
    top_student = Student.order(marks: :desc).first

    puts "Total Students : #{total}"
    puts "Average Marks  : #{average.to_f.round(2)}"

    if top_student
      puts "Top Student    : #{top_student.name}"
      puts "Top Marks      : #{top_student.marks}"
    end

  rescue => e
    puts "Error: #{e.message}"
  end


  # ----------------------------------------------------------
  # DISPLAY ONE STUDENT
  # ----------------------------------------------------------

  def print_student(student)

    puts "---------------------------------------------"
    puts "ID       : #{student.id}"
    puts "Name     : #{student.name}"
    puts "Email    : #{student.email}"
    puts "Age      : #{student.age}"
    puts "College  : #{student.college}"
    puts "Course   : #{student.course}"
    puts "Marks    : #{student.marks}"
    puts "Grade    : #{student.grade}"
    puts "---------------------------------------------"

  end


  # ----------------------------------------------------------
  # INPUT METHOD
  # ----------------------------------------------------------

  def ask(message)

    print message

    input = gets

    return "" if input.nil?

    input.chomp.strip

  end
end


# ============================================================
# MAIN PROGRAM
# ============================================================

manager = StudentManager.new


loop do

  puts "\n"
  puts "============================================="
  puts "          STUDENT MANAGEMENT SYSTEM"
  puts "============================================="
  puts "1. Add Student"
  puts "2. List Students"
  puts "3. Find Student"
  puts "4. Update Student"
  puts "5. Delete Student"
  puts "6. Search Student"
  puts "7. Filter By Course"
  puts "8. Statistics"
  puts "9. Exit"
  puts "============================================="

  print "Enter option: "

  option = gets.chomp

  case option

  when "1"
    manager.add_student

  when "2"
    manager.list_students

  when "3"
    manager.find_student

  when "4"
    manager.update_student

  when "5"
    manager.delete_student

  when "6"
    manager.search_student

  when "7"
    manager.filter_student

  when "8"
    manager.stats

  when "9"
    puts "\nThank you for using Student Manager CLI!"
    break

  else
    puts "Invalid option!"
  end

end
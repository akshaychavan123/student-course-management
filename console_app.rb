require_relative 'config/environment'

class ConsoleApp
  def initialize
    @running = true
  end

  def run
    puts "Welcome to Student-Course Management"
    puts "=" * 40
    
    while @running
      show_menu
      choice = get_choice
      handle_choice(choice)
    end
  end

  private

  def show_menu
    puts "\nMenu:"
    puts "1. Create Student"
    puts "2. List Students"
    puts "3. Create Course"
    puts "4. List Courses"
    puts "5. Enroll Student in Course"
    puts "6. List Enrollments"
    puts "7. Find Courses by Student"
    puts "8. Find Students by Course"
    puts "9. Exit"
    print "Enter choice: "
  end

  def get_choice
    gets.chomp.to_i
  end

  def handle_choice(choice)
    case choice
    when 1
      add_student
    when 2
      show_students
    when 3
      add_course
    when 4
      show_courses
    when 5
      enroll_student
    when 6
      show_enrollments
    when 7
      find_courses_for_student
    when 8
      find_students_in_course
    when 9
      exit_app
    else
      puts "Invalid choice. Please try again."
    end
  end

  def add_student
    puts "\n--- Create Student ---"
    print "Enter student name: "
    name = gets.chomp.strip
    
    print "Enter student email: "
    email = gets.chomp.strip
    
    if name.empty? || email.empty?
      puts "Error: Name and email are required."
      return
    end
    
    begin
      student = Student.create!(name: name, email: email)
      puts "Student created successfully! ID: #{student.id}"
    rescue ActiveRecord::RecordInvalid => e
      puts "Error: #{e.message}"
    end
  end

  def show_students
    puts "\n--- All Students ---"
    students = Student.all
    
    if students.empty?
      puts "No students found."
    else
      students.each do |student|
        puts "ID: #{student.id}, Name: #{student.name}, Email: #{student.email}"
      end
    end
  end

  def add_course
    puts "\n--- Create Course ---"
    print "Enter course title: "
    title = gets.chomp.strip
    
    print "Enter course code: "
    code = gets.chomp.strip
    
    if title.empty? || code.empty?
      puts "Error: Title and code are required."
      return
    end
    
    begin
      course = Course.create!(title: title, code: code)
      puts "Course created successfully! ID: #{course.id}"
    rescue ActiveRecord::RecordInvalid => e
      puts "Error: #{e.message}"
    end
  end

  def show_courses
    puts "\n--- All Courses ---"
    courses = Course.all
    
    if courses.empty?
      puts "No courses found."
    else
      courses.each do |course|
        puts "ID: #{course.id}, Title: #{course.title}, Code: #{course.code}"
      end
    end
  end

  def enroll_student
    puts "\n--- Enroll Student in Course ---"
    
    puts "Available Students:"
    students = Student.all
    if students.empty?
      puts "No students available."
      return
    end
    
    students.each { |s| puts "ID: #{s.id}, Name: #{s.name}" }
    print "Enter student ID: "
    student_id = gets.chomp.to_i
    
    puts "\nAvailable Courses:"
    courses = Course.all
    if courses.empty?
      puts "No courses available."
      return
    end
    
    courses.each { |c| puts "ID: #{c.id}, Title: #{c.title}, Code: #{c.code}" }
    print "Enter course ID: "
    course_id = gets.chomp.to_i
    
    student = Student.find_by(id: student_id)
    course = Course.find_by(id: course_id)
    
    if student.nil?
      puts "Error: Student not found."
      return
    end
    
    if course.nil?
      puts "Error: Course not found."
      return
    end
    
    begin
      enrollment = Enrollment.create!(student: student, course: course)
      puts "Enrollment successful! Student '#{student.name}' enrolled in '#{course.title}'"
    rescue ActiveRecord::RecordInvalid => e
      puts "Error: #{e.message}"
    end
  end

  def show_enrollments
    puts "\n--- All Enrollments ---"
    enrollments = Enrollment.includes(:student, :course).all
    
    if enrollments.empty?
      puts "No enrollments found."
    else
      enrollments.each do |enrollment|
        puts "Student: #{enrollment.student.name} (#{enrollment.student.email}) - Course: #{enrollment.course.title} (#{enrollment.course.code})"
      end
    end
  end

  def find_courses_for_student
    puts "\n--- Find Courses by Student ---"
    
    students = Student.all
    if students.empty?
      puts "No students available."
      return
    end
    
    students.each { |s| puts "ID: #{s.id}, Name: #{s.name}" }
    print "Enter student ID: "
    student_id = gets.chomp.to_i
    
    student = Student.find_by(id: student_id)
    if student.nil?
      puts "Error: Student not found."
      return
    end
    
    courses = student.courses
    if courses.empty?
      puts "Student '#{student.name}' is not enrolled in any courses."
    else
      puts "Courses for student '#{student.name}':"
      courses.each { |c| puts "- #{c.title} (#{c.code})" }
    end
  end

  def find_students_in_course
    puts "\n--- Find Students by Course ---"
    
    courses = Course.all
    if courses.empty?
      puts "No courses available."
      return
    end
    
    courses.each { |c| puts "ID: #{c.id}, Title: #{c.title}, Code: #{c.code}" }
    print "Enter course ID: "
    course_id = gets.chomp.to_i
    
    course = Course.find_by(id: course_id)
    if course.nil?
      puts "Error: Course not found."
      return
    end
    
    students = course.students
    if students.empty?
      puts "No students enrolled in course '#{course.title}'."
    else
      puts "Students enrolled in course '#{course.title}':"
      students.each { |s| puts "- #{s.name} (#{s.email})" }
    end
  end

  def exit_app
    puts "\nThank you for using Student-Course Management!"
    @running = false
  end
end

if __FILE__ == $0
  app = ConsoleApp.new
  app.run
end

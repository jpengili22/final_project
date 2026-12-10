puts "Deleting old data..."
Grade.destroy_all
AssessmentItem.destroy_all
Enrollment.destroy_all
Course.destroy_all
User.destroy_all

puts "Creating instructors..."
User.create!(name: "John", surname: "Smith", email: "instructor@test.com", password: "Password1", role: "instructor")
User.create!(name: "Maria", surname: "Rossi", email: "maria.rossi@test.com", password: "Password1", role: "instructor")

puts "Creating students..."
student_names = [
  ["Test", "Student"], ["Ana", "Hoxha"], ["Besa", "Krasniqi"], ["Dritan", "Leka"],
  ["Elira", "Gashi"], ["Fatjon", "Berisha"], ["Gentiana", "Shehu"], ["Klajdi", "Dervishi"],
  ["Lorena", "Meta"], ["Marin", "Kola"], ["Sara", "Basha"]
]
students = []
student_names.each do |name, surname|
  email = name.downcase + "." + surname.downcase + "@test.com"
  students << User.create!(name: name, surname: surname, email: email, password: "Password1", role: "student")
end

puts "Creating courses..."
course_data = [
  ["CS101", "Introduction to Programming", "Fall 2024"],
  ["CS102", "Object Oriented Programming", "Spr 2025"],
  ["CS201", "Data Structures", "Spr 2025"],
  ["CS150", "Databases", "Sum 2025"],
  ["CS210", "Computer Networks", "Fall 2025"],
  ["CS220", "Operating Systems", "Fall 2025"],
  ["CS301", "Software Engineering", "Spr 2026"],
  ["CS310", "Machine Learning", "Spr 2026"],
  ["CS403", "Engineering Advanced Web Applications", "Fall 2026"],
  ["CS410", "Data Warehousing", "Fall 2026"]
]

course_data.each do |code, name, semester|
  course = Course.create!(code: code, name: name, semester: semester,
                          catalog_data: "This course covers the main topics of " + name + ".")

  # every course gets the same three assessment items (30% + 30% + 40% = 100%)
  midterm = course.assessment_items.create!(title: "Midterm", weight: 0.3)
  project = course.assessment_items.create!(title: "Project", weight: 0.3)
  final = course.assessment_items.create!(title: "Final Exam", weight: 0.4)

  # 4 random students per course, each with a grade for every item
  students.sample(4).each do |student|
    enrollment = course.enrollments.create!(user: student)
    [midterm, project, final].each do |item|
      enrollment.grades.create!(assessment_item: item, score: rand(50..100))
    end
  end
end

puts "Done!"
puts "Users: #{User.count}, Courses: #{Course.count}, Enrollments: #{Enrollment.count}, Grades: #{Grade.count}"
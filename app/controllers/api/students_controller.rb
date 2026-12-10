module Api
  class StudentsController < BaseController
    before_action :require_instructor, except: [:transcript]
    before_action :set_student, only: [:show, :update, :destroy, :transcript]

    def index
      students = User.where(role: "student").order(:surname, :name)
      render json: students.map { |student| student_json(student) }
    end

    def show
      render json: student_json(@student)
    end

    def create
      student = User.new(student_params)
      student.role = "student"
      if student.save
        render json: student_json(student), status: :created
      else
        render json: { errors: student.errors.full_messages }, status: 422
      end
    end

    def update
      if @student.update(student_params)
        render json: student_json(@student)
      else
        render json: { errors: @student.errors.full_messages }, status: 422
      end
    end

    def destroy
      @student.destroy
      render json: { message: "Student was deleted." }
    end
    def transcript
      # a student can only see their own transcript
      if @current_user.role == "student" && @current_user.id != @student.id
        render json: { error: "You can only see your own transcript." }, status: :forbidden
        return
      end

      render json: {
        student: student_json(@student),
        semesters: @student.transcript(params[:start_semester], params[:end_semester])
      }
    end

    private

    def set_student
      @student = User.find_by(id: params[:id], role: "student")
      if @student.nil?
        render json: { error: "Student not found." }, status: :not_found
      end
    end

    def student_params
      permitted = params.require(:student).permit(:name, :surname, :email, :password)
      if permitted[:password].blank?
        permitted.delete(:password)
      end
      permitted
    end

    # what a student looks like in JSON (never send the password!)
    def student_json(student)
      { id: student.id, name: student.name, surname: student.surname, email: student.email }
    end
  end
end
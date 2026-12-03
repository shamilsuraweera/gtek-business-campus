page 50006 "GBC New Enrolment"
{
    Caption = 'New Enrolment';
    PageType = StandardDialog;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(CourseCodeField; CourseCode)
            {
                Caption = 'Course Code';
                ToolTip = 'Specifies the course.';
                TableRelation = "GBC Course";
            }
            field(StudentNoField; StudentNo)
            {
                Caption = 'Student No.';
                ToolTip = 'Specifies the student.';
                TableRelation = "GBC Student";
            }
        }
    }

    var
        CourseCode: Code[20];
        StudentNo: Code[20];

    procedure GetCourseCode(): Code[20]
    begin
        exit(CourseCode);
    end;

    procedure GetStudentNo(): Code[20]
    begin
        exit(StudentNo);
    end;
}

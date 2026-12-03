page 50010 "GBC Attendance Sheet"
{
    Caption = 'Attendance Sheet';
    PageType = List;
    SourceTable = "GBC Enrolment";
    ApplicationArea = All;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Students)
            {
                field("Student No."; Rec."Student No.")
                {
                    ToolTip = 'Specifies the student.';
                    Editable = false;
                }
                field(StudentName; Student.Name)
                {
                    Caption = 'Name';
                    ToolTip = 'Specifies the student name.';
                    Editable = false;
                }
                field(Present; Present)
                {
                    Caption = 'Present';
                    ToolTip = 'Specifies whether the student attended. Locked once the result is final.';
                    Editable = IsOpen;

                    trigger OnValidate()
                    begin
                        AssessmentMgt.MarkAttendance(Rec, ClassSession."Session No.", Present);
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MarkAllPresent)
            {
                Caption = 'Mark All Present';
                ToolTip = 'Mark every student present, except those with a final result.';
                Image = SelectEntries;

                trigger OnAction()
                begin
                    AssessmentMgt.MarkAllPresent(ClassSession);
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            actionref(MarkAllPresent_Promoted; MarkAllPresent) { }
        }
    }

    trigger OnOpenPage()
    begin
        // Filter group 2 stops the user from removing these filters.
        Rec.FilterGroup(2);
        Rec.SetRange("Course Code", ClassSession."Course Code");
        Rec.SetRange(Status, Rec.Status::Confirmed);
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetRecord()
    begin
        if not Student.Get(Rec."Student No.") then
            Clear(Student);
        Present := AssessmentMgt.IsPresent(Rec."Entry No.", ClassSession."Session No.");
        IsOpen := Rec.Result = Rec.Result::" ";
    end;

    var
        ClassSession: Record "GBC Class Session";
        Student: Record "GBC Student";
        AssessmentMgt: Codeunit "GBC Assessment Mgt.";
        Present: Boolean;
        IsOpen: Boolean;

    procedure SetSession(NewClassSession: Record "GBC Class Session")
    begin
        ClassSession := NewClassSession;
    end;
}

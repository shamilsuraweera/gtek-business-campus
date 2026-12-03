page 50005 "GBC Enrolment List"
{
    Caption = 'Enrolments';
    PageType = List;
    SourceTable = "GBC Enrolment";
    ApplicationArea = All;
    UsageCategory = Lists;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Enrolments)
            {
                field("Entry No."; Rec."Entry No.") { ToolTip = 'Specifies the entry number.'; }
                field("Course Code"; Rec."Course Code") { ToolTip = 'Specifies the course.'; }
                field("Student No."; Rec."Student No.") { ToolTip = 'Specifies the student.'; }
                field(Status; Rec.Status) { ToolTip = 'Specifies the enrolment status.'; }
                field("Enrolment Date"; Rec."Enrolment Date") { ToolTip = 'Specifies when the student enrolled.'; }
                field("Sales Invoice No."; Rec."Sales Invoice No.") { ToolTip = 'Specifies the course fee invoice.'; }
                field(Score; Rec.Score) { ToolTip = 'Specifies the score.'; }
                field("Attendance %"; Rec."Attendance %") { ToolTip = 'Specifies the attendance when the result was finalised.'; }
                field(Result; Rec.Result) { ToolTip = 'Specifies the final result.'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(EnterScore)
            {
                Caption = 'Enter Score';
                ToolTip = 'Enter the score for this enrolment.';
                Image = Edit;

                trigger OnAction()
                var
                    ScoreDialog: Page "GBC Enter Score";
                begin
                    ScoreDialog.SetScore(Rec.Score);
                    if ScoreDialog.RunModal() <> Action::OK then
                        exit;
                    AssessmentMgt.EnterScore(Rec, ScoreDialog.GetScore());
                    CurrPage.Update(false);
                end;
            }
            action(FinaliseResult)
            {
                Caption = 'Finalise Result';
                ToolTip = 'Calculate pass or fail and lock attendance and score.';
                Image = Completed;

                trigger OnAction()
                begin
                    AssessmentMgt.FinaliseResult(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ReopenResult)
            {
                Caption = 'Reopen Result';
                ToolTip = 'Clear the final result so attendance and score can change.';
                Image = ReOpen;

                trigger OnAction()
                begin
                    AssessmentMgt.Reopen(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(NewEnrolment)
            {
                Caption = 'New Enrolment';
                ToolTip = 'Enrol a student in a course.';
                Image = New;

                trigger OnAction()
                var
                    NewEnrolmentDialog: Page "GBC New Enrolment";
                begin
                    if NewEnrolmentDialog.RunModal() <> Action::OK then
                        exit;
                    EnrolmentMgt.Enrol(NewEnrolmentDialog.GetCourseCode(), NewEnrolmentDialog.GetStudentNo());
                    CurrPage.Update(false);
                end;
            }
            action(Confirm)
            {
                Caption = 'Confirm';
                ToolTip = 'Confirm the enrolment and create the course fee invoice.';
                Image = Approve;

                trigger OnAction()
                begin
                    EnrolmentMgt.Confirm(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(CancelEnrolment)
            {
                Caption = 'Cancel Enrolment';
                ToolTip = 'Cancel the enrolment and delete its unposted invoice.';
                Image = Cancel;

                trigger OnAction()
                begin
                    if not Confirm(CancelQst, false) then
                        exit;
                    EnrolmentMgt.Cancel(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
        area(Navigation)
        {
            action(Attendance)
            {
                Caption = 'Attendance';
                ToolTip = 'Record attendance for this enrolment.';
                Image = Absence;
                RunObject = page "GBC Attendance";
                RunPageLink = "Enrolment Entry No." = field("Entry No."), "Course Code" = field("Course Code");
            }
        }
        area(Promoted)
        {
            actionref(Attendance_Promoted; Attendance) { }
            actionref(EnterScore_Promoted; EnterScore) { }
            actionref(Finalise_Promoted; FinaliseResult) { }
            actionref(Reopen_Promoted; ReopenResult) { }
            actionref(NewEnrolment_Promoted; NewEnrolment) { }
            actionref(Confirm_Promoted; Confirm) { }
            actionref(CancelEnrolment_Promoted; CancelEnrolment) { }
        }
    }

    var
        EnrolmentMgt: Codeunit "GBC Enrolment Mgt.";
        AssessmentMgt: Codeunit "GBC Assessment Mgt.";
        CancelQst: Label 'Cancel this enrolment? Any unposted fee invoice will be deleted.';
}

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
            }
        }
    }

    actions
    {
        area(Processing)
        {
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
        area(Promoted)
        {
            actionref(NewEnrolment_Promoted; NewEnrolment) { }
            actionref(Confirm_Promoted; Confirm) { }
            actionref(CancelEnrolment_Promoted; CancelEnrolment) { }
        }
    }

    var
        EnrolmentMgt: Codeunit "GBC Enrolment Mgt.";
        CancelQst: Label 'Cancel this enrolment? Any unposted fee invoice will be deleted.';
}

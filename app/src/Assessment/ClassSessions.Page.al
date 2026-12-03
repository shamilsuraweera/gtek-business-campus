page 50007 "GBC Class Sessions"
{
    Caption = 'Class Sessions';
    PageType = List;
    SourceTable = "GBC Class Session";
    ApplicationArea = All;

    actions
    {
        area(Processing)
        {
            action(AttendanceSheet)
            {
                Caption = 'Attendance Sheet';
                ToolTip = 'Mark attendance for the whole class.';
                Image = Absence;

                trigger OnAction()
                var
                    Sheet: Page "GBC Attendance Sheet";
                begin
                    Rec.TestField("Session No.");
                    Sheet.SetSession(Rec);
                    Sheet.Run();
                end;
            }
        }
        area(Promoted)
        {
            actionref(AttendanceSheet_Promoted; AttendanceSheet) { }
        }
    }

    layout
    {
        area(Content)
        {
            repeater(Sessions)
            {
                field("Course Code"; Rec."Course Code") { ToolTip = 'Specifies the course.'; }
                field("Session No."; Rec."Session No.") { ToolTip = 'Specifies the session number.'; }
                field("Session Date"; Rec."Session Date") { ToolTip = 'Specifies the session date.'; }
                field(Description; Rec.Description) { ToolTip = 'Specifies the topic of the session.'; }
            }
        }
    }
}

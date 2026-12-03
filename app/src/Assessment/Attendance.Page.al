page 50008 "GBC Attendance"
{
    Caption = 'Attendance';
    PageType = List;
    SourceTable = "GBC Attendance";
    ApplicationArea = All;
    DelayedInsert = true;
    // Fills Course Code from the page link, which the Session No. relation needs.
    PopulateAllFields = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Session No."; Rec."Session No.") { ToolTip = 'Specifies the class session.'; }
                field(Present; Rec.Present) { ToolTip = 'Specifies whether the student attended.'; }
            }
        }
    }
}

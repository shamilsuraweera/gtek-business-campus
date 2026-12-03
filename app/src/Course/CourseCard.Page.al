page 50001 "GBC Course Card"
{
    Caption = 'Course';
    PageType = Card;
    SourceTable = "GBC Course";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("Code"; Rec."Code") { ToolTip = 'Specifies the course code.'; }
                field(Name; Rec.Name) { ToolTip = 'Specifies the course name.'; }
                field(Capacity; Rec.Capacity) { ToolTip = 'Specifies the maximum number of confirmed students.'; }
                field(Fee; Rec.Fee) { ToolTip = 'Specifies the course fee.'; }
                field("Pass Mark"; Rec."Pass Mark") { ToolTip = 'Specifies the lowest passing score.'; }
                field("Min. Attendance %"; Rec."Min. Attendance %") { ToolTip = 'Specifies the attendance needed to pass.'; }
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            action(Sessions)
            {
                Caption = 'Class Sessions';
                ToolTip = 'Show the class sessions of this course.';
                Image = Calendar;
                RunObject = page "GBC Class Sessions";
                RunPageLink = "Course Code" = field("Code");
            }
        }
        area(Promoted)
        {
            actionref(Sessions_Promoted; Sessions) { }
        }
    }
}

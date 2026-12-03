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
            }
        }
    }
}

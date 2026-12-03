page 50007 "GBC Class Sessions"
{
    Caption = 'Class Sessions';
    PageType = List;
    SourceTable = "GBC Class Session";
    ApplicationArea = All;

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

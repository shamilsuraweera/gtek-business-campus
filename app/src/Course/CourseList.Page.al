page 50000 "GBC Course List"
{
    Caption = 'Courses';
    PageType = List;
    SourceTable = "GBC Course";
    CardPageId = "GBC Course Card";
    ApplicationArea = All;
    UsageCategory = Lists;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Courses)
            {
                field("Code"; Rec."Code") { ToolTip = 'Specifies the course code.'; }
                field(Name; Rec.Name) { ToolTip = 'Specifies the course name.'; }
                field(Capacity; Rec.Capacity) { ToolTip = 'Specifies the maximum number of confirmed students.'; }
                field(Fee; Rec.Fee) { ToolTip = 'Specifies the course fee.'; }
            }
        }
    }
}

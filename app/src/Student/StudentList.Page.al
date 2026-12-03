page 50002 "GBC Student List"
{
    Caption = 'Students';
    PageType = List;
    SourceTable = "GBC Student";
    CardPageId = "GBC Student Card";
    ApplicationArea = All;
    UsageCategory = Lists;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Students)
            {
                field("No."; Rec."No.") { ToolTip = 'Specifies the student number.'; }
                field(Name; Rec.Name) { ToolTip = 'Specifies the student name.'; }
                field(Email; Rec.Email) { ToolTip = 'Specifies the student email address.'; }
                field("Customer No."; Rec."Customer No.") { ToolTip = 'Specifies the customer who is billed for this student.'; }
            }
        }
    }
}

page 50003 "GBC Student Card"
{
    Caption = 'Student';
    PageType = Card;
    SourceTable = "GBC Student";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("No."; Rec."No.") { ToolTip = 'Specifies the student number.'; }
                field(Name; Rec.Name) { ToolTip = 'Specifies the student name.'; }
                field(Email; Rec.Email) { ToolTip = 'Specifies the student email address.'; }
                field("Customer No."; Rec."Customer No.") { ToolTip = 'Specifies the customer who is billed for this student.'; }
            }
        }
    }
}

page 50004 "GBC LMS Setup"
{
    Caption = 'LMS Setup';
    PageType = Card;
    SourceTable = "GBC LMS Setup";
    ApplicationArea = All;
    UsageCategory = Administration;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Fees)
            {
                Caption = 'Fees';

                field("Course Fee G/L Account No."; Rec."Course Fee G/L Account No.") { ToolTip = 'Specifies the G/L account used on course fee invoices.'; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;
}

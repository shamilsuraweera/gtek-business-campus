table 50000 "GBC Course"
{
    Caption = 'Course';
    DataClassification = CustomerContent;
    LookupPageId = "GBC Course List";
    DrillDownPageId = "GBC Course List";

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            NotBlank = true;
        }
        field(2; Name; Text[100])
        {
            Caption = 'Name';
        }
        field(3; Capacity; Integer)
        {
            Caption = 'Capacity';
            MinValue = 0;
        }
        field(4; Fee; Decimal)
        {
            Caption = 'Fee';
            MinValue = 0;
            AutoFormatType = 1;
        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }
}

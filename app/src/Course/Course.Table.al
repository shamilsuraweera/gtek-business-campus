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
        field(5; "Pass Mark"; Decimal)
        {
            Caption = 'Pass Mark';
            MinValue = 0;
            MaxValue = 100;
            AutoFormatType = 0;
        }
        field(6; "Min. Attendance %"; Decimal)
        {
            Caption = 'Min. Attendance %';
            MinValue = 0;
            MaxValue = 100;
            AutoFormatType = 0;
        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }

    trigger OnDelete()
    var
        Enrolment: Record "GBC Enrolment";
        ClassSession: Record "GBC Class Session";
    begin
        Enrolment.SetRange("Course Code", "Code");
        if not Enrolment.IsEmpty() then
            Error(HasEnrolmentsErr, "Code");

        ClassSession.SetRange("Course Code", "Code");
        ClassSession.DeleteAll(true);
    end;

    var
        HasEnrolmentsErr: Label 'Course %1 has enrolments and cannot be deleted.', Comment = '%1 = Course Code';
}

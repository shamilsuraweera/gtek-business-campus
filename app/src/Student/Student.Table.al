table 50001 "GBC Student"
{
    Caption = 'Student';
    DataClassification = CustomerContent;
    LookupPageId = "GBC Student List";
    DrillDownPageId = "GBC Student List";

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            NotBlank = true;
        }
        field(2; Name; Text[100])
        {
            Caption = 'Name';
            DataClassification = EndUserIdentifiableInformation;
        }
        field(3; Email; Text[80])
        {
            Caption = 'Email';
            DataClassification = EndUserIdentifiableInformation;
            ExtendedDatatype = EMail;
        }
        field(4; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            TableRelation = Customer;
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }

    trigger OnDelete()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        Enrolment.SetRange("Student No.", "No.");
        if not Enrolment.IsEmpty() then
            Error(HasEnrolmentsErr, "No.");
    end;

    var
        HasEnrolmentsErr: Label 'Student %1 has enrolments and cannot be deleted.', Comment = '%1 = Student No.';
}

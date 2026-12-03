table 50003 "GBC LMS Setup"
{
    Caption = 'LMS Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(2; "Course Fee G/L Account No."; Code[20])
        {
            Caption = 'Course Fee G/L Account No.';
            TableRelation = "G/L Account" where("Account Type" = const(Posting), "Direct Posting" = const(true));
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}

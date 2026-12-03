table 50002 "GBC Enrolment"
{
    Caption = 'Enrolment';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(2; "Course Code"; Code[20])
        {
            Caption = 'Course Code';
            TableRelation = "GBC Course";
        }
        field(3; "Student No."; Code[20])
        {
            Caption = 'Student No.';
            TableRelation = "GBC Student";
        }
        field(4; Status; Enum "GBC Enrolment Status")
        {
            Caption = 'Status';
        }
        field(5; "Enrolment Date"; Date)
        {
            Caption = 'Enrolment Date';
        }
        field(6; "Sales Invoice No."; Code[20])
        {
            Caption = 'Sales Invoice No.';
            Editable = false;
        }
        field(7; Score; Decimal)
        {
            Caption = 'Score';
            MinValue = 0;
            MaxValue = 100;
            AutoFormatType = 0;
            Editable = false;
        }
        field(8; "Score Entered"; Boolean)
        {
            Caption = 'Score Entered';
            Editable = false;
        }
        field(9; "Attendance %"; Decimal)
        {
            Caption = 'Attendance %';
            AutoFormatType = 0;
            Editable = false;
        }
        field(10; Result; Enum "GBC Course Result")
        {
            Caption = 'Result';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(CourseStatus; "Course Code", Status) { }
    }

    trigger OnDelete()
    var
        Attendance: Record "GBC Attendance";
    begin
        if Status = Status::Confirmed then
            Error(ConfirmedErr, "Entry No.");
        TestField("Sales Invoice No.", '');

        Attendance.SetRange("Enrolment Entry No.", "Entry No.");
        if ("Score Entered") or (not Attendance.IsEmpty()) then
            Error(HasHistoryErr, "Entry No.");
    end;

    var
        ConfirmedErr: Label 'Enrolment %1 is confirmed. Cancel it before deleting.', Comment = '%1 = Entry No.';
        HasHistoryErr: Label 'Enrolment %1 has attendance or a score and cannot be deleted.', Comment = '%1 = Entry No.';
}

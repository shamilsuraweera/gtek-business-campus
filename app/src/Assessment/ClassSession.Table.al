table 50004 "GBC Class Session"
{
    Caption = 'Class Session';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Course Code"; Code[20])
        {
            Caption = 'Course Code';
            TableRelation = "GBC Course";
            NotBlank = true;
        }
        field(2; "Session No."; Integer)
        {
            Caption = 'Session No.';
            MinValue = 1;
        }
        field(3; "Session Date"; Date)
        {
            Caption = 'Session Date';
        }
        field(4; Description; Text[100])
        {
            Caption = 'Description';
        }
    }

    keys
    {
        key(PK; "Course Code", "Session No.")
        {
            Clustered = true;
        }
    }

    trigger OnDelete()
    var
        Attendance: Record "GBC Attendance";
    begin
        Attendance.SetRange("Course Code", "Course Code");
        Attendance.SetRange("Session No.", "Session No.");
        if not Attendance.IsEmpty() then
            Error(HasAttendanceErr, "Session No.");
    end;

    trigger OnRename()
    begin
        Error(RenameErr);
    end;

    var
        HasAttendanceErr: Label 'Session %1 has attendance and cannot be deleted.', Comment = '%1 = Session No.';
        RenameErr: Label 'A class session cannot be renamed.';
}

table 50005 "GBC Attendance"
{
    Caption = 'Attendance';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Enrolment Entry No."; Integer)
        {
            Caption = 'Enrolment Entry No.';
            TableRelation = "GBC Enrolment";
        }
        field(2; "Session No."; Integer)
        {
            Caption = 'Session No.';
            TableRelation = "GBC Class Session"."Session No." where("Course Code" = field("Course Code"));
        }
        field(3; "Course Code"; Code[20])
        {
            Caption = 'Course Code';
            TableRelation = "GBC Course";
            Editable = false;
        }
        field(4; Present; Boolean)
        {
            Caption = 'Present';
        }
    }

    keys
    {
        key(PK; "Enrolment Entry No.", "Session No.")
        {
            Clustered = true;
        }
        key(Session; "Course Code", "Session No.") { }
    }

    trigger OnInsert()
    begin
        AssessmentMgt.CheckAttendance(Rec);
    end;

    trigger OnModify()
    begin
        AssessmentMgt.CheckAttendance(Rec);
    end;

    trigger OnDelete()
    begin
        AssessmentMgt.CheckOpen(Rec."Enrolment Entry No.");
    end;

    trigger OnRename()
    begin
        Error(RenameErr);
    end;

    var
        AssessmentMgt: Codeunit "GBC Assessment Mgt.";
        RenameErr: Label 'An attendance line cannot be renamed. Delete it and create a new one.';
}

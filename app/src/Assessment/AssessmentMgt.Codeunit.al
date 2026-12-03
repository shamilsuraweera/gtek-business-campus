codeunit 50002 "GBC Assessment Mgt."
{
    var
        FinalisedErr: Label 'The result of enrolment %1 is final. Reopen it before making changes.', Comment = '%1 = Entry No.';
        ScoreRangeErr: Label 'The score must be between 0 and 100.';
        NoScoreErr: Label 'Enter a score before finalising the result.';
        NoSessionsErr: Label 'Course %1 requires attendance but has no class sessions.', Comment = '%1 = Course Code';

    procedure MarkAttendance(Enrolment: Record "GBC Enrolment"; SessionNo: Integer; Present: Boolean)
    var
        Attendance: Record "GBC Attendance";
        Exists: Boolean;
    begin
        Exists := Attendance.Get(Enrolment."Entry No.", SessionNo);
        Attendance."Enrolment Entry No." := Enrolment."Entry No.";
        Attendance."Session No." := SessionNo;
        Attendance.Present := Present;
        if Exists then
            Attendance.Modify(true)
        else
            Attendance.Insert(true);
    end;

    procedure IsPresent(EnrolmentEntryNo: Integer; SessionNo: Integer): Boolean
    var
        Attendance: Record "GBC Attendance";
    begin
        if Attendance.Get(EnrolmentEntryNo, SessionNo) then
            exit(Attendance.Present);
        exit(false);
    end;

    /// Marks every confirmed student of the course present. Final results are left unchanged.
    procedure MarkAllPresent(ClassSession: Record "GBC Class Session")
    var
        Enrolment: Record "GBC Enrolment";
    begin
        Enrolment.SetRange("Course Code", ClassSession."Course Code");
        Enrolment.SetRange(Status, Enrolment.Status::Confirmed);
        Enrolment.SetRange(Result, Enrolment.Result::" ");
        if Enrolment.FindSet() then
            repeat
                MarkAttendance(Enrolment, ClassSession."Session No.", true);
            until Enrolment.Next() = 0;
    end;

    procedure EnterScore(var Enrolment: Record "GBC Enrolment"; NewScore: Decimal)
    begin
        CheckOpen(Enrolment."Entry No.");
        if (NewScore < 0) or (NewScore > 100) then
            Error(ScoreRangeErr);

        Enrolment.Score := NewScore;
        Enrolment."Score Entered" := true;
        Enrolment.Modify(true);
    end;

    /// Sessions without an attendance line count as absent.
    procedure AttendancePercentage(Enrolment: Record "GBC Enrolment"): Decimal
    var
        ClassSession: Record "GBC Class Session";
        Attendance: Record "GBC Attendance";
        SessionCount: Integer;
    begin
        ClassSession.SetRange("Course Code", Enrolment."Course Code");
        SessionCount := ClassSession.Count();
        if SessionCount = 0 then
            exit(0);

        Attendance.SetRange("Enrolment Entry No.", Enrolment."Entry No.");
        Attendance.SetRange(Present, true);
        exit(Round(Attendance.Count() / SessionCount * 100, 0.01));
    end;

    procedure FinaliseResult(var Enrolment: Record "GBC Enrolment")
    var
        Course: Record "GBC Course";
        ClassSession: Record "GBC Class Session";
    begin
        CheckOpen(Enrolment."Entry No.");
        if not Enrolment."Score Entered" then
            Error(NoScoreErr);

        Course.Get(Enrolment."Course Code");
        ClassSession.SetRange("Course Code", Course."Code");
        if (Course."Min. Attendance %" > 0) and ClassSession.IsEmpty() then
            Error(NoSessionsErr, Course."Code");

        Enrolment."Attendance %" := AttendancePercentage(Enrolment);
        if (Enrolment.Score >= Course."Pass Mark") and (Enrolment."Attendance %" >= Course."Min. Attendance %") then
            Enrolment.Result := Enrolment.Result::Passed
        else
            Enrolment.Result := Enrolment.Result::Failed;
        Enrolment.Modify(true);
    end;

    procedure Reopen(var Enrolment: Record "GBC Enrolment")
    begin
        Enrolment.TestField(Status, Enrolment.Status::Confirmed);
        Enrolment.Result := Enrolment.Result::" ";
        Enrolment."Attendance %" := 0;
        Enrolment.Modify(true);
    end;

    procedure CheckAttendance(var Attendance: Record "GBC Attendance")
    var
        Enrolment: Record "GBC Enrolment";
        ClassSession: Record "GBC Class Session";
    begin
        CheckOpen(Attendance."Enrolment Entry No.");
        Enrolment.Get(Attendance."Enrolment Entry No.");
        Attendance."Course Code" := Enrolment."Course Code";
        ClassSession.Get(Attendance."Course Code", Attendance."Session No.");
    end;

    /// Attendance and scores can change only on a confirmed enrolment without a final result.
    procedure CheckOpen(EnrolmentEntryNo: Integer)
    var
        Enrolment: Record "GBC Enrolment";
    begin
        Enrolment.Get(EnrolmentEntryNo);
        Enrolment.TestField(Status, Enrolment.Status::Confirmed);
        if Enrolment.Result <> Enrolment.Result::" " then
            Error(FinalisedErr, EnrolmentEntryNo);
    end;
}

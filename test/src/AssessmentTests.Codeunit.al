codeunit 50103 "GBC Assessment Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        EnrolmentMgt: Codeunit "GBC Enrolment Mgt.";
        AssessmentMgt: Codeunit "GBC Assessment Mgt.";

    [Test]
    procedure AttendanceCountsUnmarkedSessionsAsAbsent()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateConfirmed(Enrolment, 'A1', 4);
        AssessmentMgt.MarkAttendance(Enrolment, 1, true);
        AssessmentMgt.MarkAttendance(Enrolment, 2, true);
        AssessmentMgt.MarkAttendance(Enrolment, 3, false);

        Assert.AreEqual(50, AssessmentMgt.AttendancePercentage(Enrolment), 'Wrong attendance.');
    end;

    [Test]
    procedure PassesAtExactlyPassMarkAndMinimumAttendance()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateConfirmed(Enrolment, 'A2', 4);
        MarkPresent(Enrolment, 3);
        AssessmentMgt.EnterScore(Enrolment, 50);

        AssessmentMgt.FinaliseResult(Enrolment);

        Assert.AreEqual(Enrolment.Result::Passed, Enrolment.Result, 'Must pass.');
    end;

    [Test]
    procedure FailsBelowPassMark()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateConfirmed(Enrolment, 'A3', 4);
        MarkPresent(Enrolment, 4);
        AssessmentMgt.EnterScore(Enrolment, 49);

        AssessmentMgt.FinaliseResult(Enrolment);

        Assert.AreEqual(Enrolment.Result::Failed, Enrolment.Result, 'Must fail on score.');
    end;

    [Test]
    procedure FailsBelowMinimumAttendance()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateConfirmed(Enrolment, 'A4', 4);
        MarkPresent(Enrolment, 2);
        AssessmentMgt.EnterScore(Enrolment, 90);

        AssessmentMgt.FinaliseResult(Enrolment);

        Assert.AreEqual(Enrolment.Result::Failed, Enrolment.Result, 'Must fail on attendance.');
    end;

    [Test]
    procedure FinalResultLocksAttendanceUntilReopened()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateConfirmed(Enrolment, 'A5', 4);
        AssessmentMgt.EnterScore(Enrolment, 90);
        AssessmentMgt.FinaliseResult(Enrolment);
        Commit();

        asserterror AssessmentMgt.MarkAttendance(Enrolment, 1, true);
        Assert.ExpectedError('is final');

        AssessmentMgt.Reopen(Enrolment);
        AssessmentMgt.MarkAttendance(Enrolment, 1, true);
    end;

    [Test]
    procedure FinaliseWithoutScoreFails()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateConfirmed(Enrolment, 'A6', 1);

        asserterror AssessmentMgt.FinaliseResult(Enrolment);

        Assert.ExpectedError('Enter a score');
    end;

    [Test]
    procedure AttendanceNeedsConfirmedEnrolment()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateConfirmed(Enrolment, 'A7', 1);
        EnrolmentMgt.Cancel(Enrolment);

        asserterror AssessmentMgt.MarkAttendance(Enrolment, 1, true);

        Assert.ExpectedError('Status');
    end;

    local procedure CreateConfirmed(var Enrolment: Record "GBC Enrolment"; CourseCode: Code[20]; SessionCount: Integer)
    var
        Course: Record "GBC Course";
        Student: Record "GBC Student";
        ClassSession: Record "GBC Class Session";
        i: Integer;
    begin
        Course."Code" := CourseCode;
        Course.Capacity := 10;
        Course."Pass Mark" := 50;
        Course."Min. Attendance %" := 75;
        Course.Insert(true);
        Student."No." := CourseCode;
        Student.Insert(true);
        for i := 1 to SessionCount do begin
            ClassSession."Course Code" := CourseCode;
            ClassSession."Session No." := i;
            ClassSession.Insert(true);
        end;
        Enrolment := EnrolmentMgt.Enrol(CourseCode, Student."No.");
        EnrolmentMgt.Confirm(Enrolment);
    end;

    local procedure MarkPresent(Enrolment: Record "GBC Enrolment"; SessionCount: Integer)
    var
        i: Integer;
    begin
        for i := 1 to SessionCount do
            AssessmentMgt.MarkAttendance(Enrolment, i, true);
    end;
}

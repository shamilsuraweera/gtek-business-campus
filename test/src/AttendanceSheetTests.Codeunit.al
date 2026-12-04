codeunit 50106 "GBC Attendance Sheet Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        EnrolmentMgt: Codeunit "GBC Enrolment Mgt.";
        AssessmentMgt: Codeunit "GBC Assessment Mgt.";

    [Test]
    procedure SheetListsOnlyConfirmedStudentsAndSavesAttendance()
    var
        ClassSession: Record "GBC Class Session";
        Confirmed: Record "GBC Enrolment";
        Sessions: TestPage "GBC Class Sessions";
        Sheet: TestPage "GBC Attendance Sheet";
    begin
        CreateCourse('S1', ClassSession);
        CreateEnrolment(Confirmed, 'S1', 'SH1');
        EnrolmentMgt.Confirm(Confirmed);
        CreateRequested('S1', 'SH2');

        Sessions.OpenView();
        Sessions.GoToRecord(ClassSession);
        Sheet.Trap();
        Sessions.AttendanceSheet.Invoke();

        Assert.IsTrue(Sheet.First(), 'Sheet is empty.');
        Sheet."Student No.".AssertEquals('SH1');
        Sheet.Present.SetValue(true);
        Assert.IsFalse(Sheet.Next(), 'Only confirmed students belong on the sheet.');
        Assert.IsTrue(AssessmentMgt.IsPresent(Confirmed."Entry No.", 1), 'Attendance not saved.');
    end;

    [Test]
    procedure MarkAllPresentSkipsFinalResults()
    var
        ClassSession: Record "GBC Class Session";
        Open: Record "GBC Enrolment";
        Final: Record "GBC Enrolment";
    begin
        CreateCourse('S2', ClassSession);
        CreateEnrolment(Open, 'S2', 'SH3');
        EnrolmentMgt.Confirm(Open);
        CreateEnrolment(Final, 'S2', 'SH4');
        EnrolmentMgt.Confirm(Final);
        AssessmentMgt.EnterScore(Final, 70);
        AssessmentMgt.FinaliseResult(Final);

        AssessmentMgt.MarkAllPresent(ClassSession);

        Assert.IsTrue(AssessmentMgt.IsPresent(Open."Entry No.", 1), 'Open student must be present.');
        Assert.IsFalse(AssessmentMgt.IsPresent(Final."Entry No.", 1), 'Final result must not change.');
    end;

    local procedure CreateCourse(CourseCode: Code[20]; var ClassSession: Record "GBC Class Session")
    var
        Course: Record "GBC Course";
    begin
        Course."Code" := CourseCode;
        Course.Capacity := 10;
        Course.Insert(true);
        ClassSession."Course Code" := CourseCode;
        ClassSession."Session No." := 1;
        ClassSession.Insert(true);
    end;

    local procedure CreateEnrolment(var Enrolment: Record "GBC Enrolment"; CourseCode: Code[20]; StudentNo: Code[20])
    var
        Student: Record "GBC Student";
    begin
        Student."No." := StudentNo;
        Student.Insert(true);
        Enrolment := EnrolmentMgt.Enrol(CourseCode, StudentNo);
    end;

    local procedure CreateRequested(CourseCode: Code[20]; StudentNo: Code[20])
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateEnrolment(Enrolment, CourseCode, StudentNo);
    end;
}

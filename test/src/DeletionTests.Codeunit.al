codeunit 50105 "GBC Deletion Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        LibrarySales: Codeunit "Library - Sales";
        EnrolmentMgt: Codeunit "GBC Enrolment Mgt.";
        AssessmentMgt: Codeunit "GBC Assessment Mgt.";

    [Test]
    procedure CannotDeleteCourseWithEnrolments()
    var
        Course: Record "GBC Course";
        Enrolment: Record "GBC Enrolment";
    begin
        CreateEnrolment(Enrolment, 'D1');
        Course.Get('D1');

        asserterror Course.Delete(true);

        Assert.ExpectedError('has enrolments');
    end;

    [Test]
    procedure DeletingUnusedCourseDeletesItsSessions()
    var
        Course: Record "GBC Course";
        ClassSession: Record "GBC Class Session";
    begin
        Course."Code" := 'D2';
        Course.Insert(true);
        CreateSession('D2');

        Course.Delete(true);

        ClassSession.SetRange("Course Code", 'D2');
        Assert.RecordIsEmpty(ClassSession);
    end;

    [Test]
    procedure CannotDeleteStudentWithEnrolments()
    var
        Student: Record "GBC Student";
        Enrolment: Record "GBC Enrolment";
    begin
        CreateEnrolment(Enrolment, 'D3');
        Student.Get('D3');

        asserterror Student.Delete(true);

        Assert.ExpectedError('has enrolments');
    end;

    [Test]
    procedure CanDeleteRequestedEnrolment()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateEnrolment(Enrolment, 'D4');

        Assert.IsTrue(Enrolment.Delete(true), 'Requested enrolment must be deletable.');
    end;

    [Test]
    procedure CannotDeleteConfirmedEnrolment()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateEnrolment(Enrolment, 'D5');
        EnrolmentMgt.Confirm(Enrolment);

        asserterror Enrolment.Delete(true);

        Assert.ExpectedError('is confirmed');
    end;

    [Test]
    procedure CannotDeleteCancelledEnrolmentWithAttendance()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateEnrolment(Enrolment, 'D6');
        CreateSession('D6');
        EnrolmentMgt.Confirm(Enrolment);
        AssessmentMgt.MarkAttendance(Enrolment, 1, true);
        EnrolmentMgt.Cancel(Enrolment);

        asserterror Enrolment.Delete(true);

        Assert.ExpectedError('has attendance or a score');
    end;

    [Test]
    procedure CannotDeleteCustomerLinkedToStudent()
    var
        Customer: Record Customer;
        Student: Record "GBC Student";
    begin
        LibrarySales.CreateCustomer(Customer);
        Student."No." := 'D7';
        Student."Customer No." := Customer."No.";
        Student.Insert(true);

        asserterror Customer.Delete(true);

        Assert.ExpectedError('is linked to student');
    end;

    [Test]
    procedure RenamingCourseKeepsRelatedRecords()
    var
        Course: Record "GBC Course";
        Enrolment: Record "GBC Enrolment";
        ClassSession: Record "GBC Class Session";
        Attendance: Record "GBC Attendance";
    begin
        CreateEnrolment(Enrolment, 'D8');
        CreateSession('D8');
        EnrolmentMgt.Confirm(Enrolment);
        AssessmentMgt.MarkAttendance(Enrolment, 1, true);
        Course.Get('D8');

        Course.Rename('D8NEW');

        Enrolment.Get(Enrolment."Entry No.");
        Assert.AreEqual('D8NEW', Enrolment."Course Code", 'Enrolment not renamed.');
        Assert.IsTrue(ClassSession.Get('D8NEW', 1), 'Session not renamed.');
        Attendance.Get(Enrolment."Entry No.", 1);
        Assert.AreEqual('D8NEW', Attendance."Course Code", 'Attendance not renamed.');
    end;

    local procedure CreateEnrolment(var Enrolment: Record "GBC Enrolment"; CourseCode: Code[20])
    var
        Course: Record "GBC Course";
        Student: Record "GBC Student";
    begin
        Course."Code" := CourseCode;
        Course.Capacity := 10;
        Course.Insert(true);
        Student."No." := CourseCode;
        Student.Insert(true);
        Enrolment := EnrolmentMgt.Enrol(CourseCode, Student."No.");
    end;

    local procedure CreateSession(CourseCode: Code[20])
    var
        ClassSession: Record "GBC Class Session";
    begin
        ClassSession."Course Code" := CourseCode;
        ClassSession."Session No." := 1;
        ClassSession.Insert(true);
    end;
}

codeunit 50100 "GBC Enrolment Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        EnrolmentMgt: Codeunit "GBC Enrolment Mgt.";

    [Test]
    procedure EnrolCreatesRequestedEnrolment()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateCourse('C1', 10);
        CreateStudent('S1');

        Enrolment := EnrolmentMgt.Enrol('C1', 'S1');

        Assert.AreEqual(Enrolment.Status::Requested, Enrolment.Status, 'New enrolment must be Requested.');
    end;

    [Test]
    procedure EnrolTwiceFails()
    begin
        CreateCourse('C2', 10);
        CreateStudent('S2');
        EnrolmentMgt.Enrol('C2', 'S2');

        asserterror EnrolmentMgt.Enrol('C2', 'S2');

        Assert.ExpectedError('already enrolled');
    end;

    [Test]
    procedure CanEnrolAgainAfterCancel()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateCourse('C3', 10);
        CreateStudent('S3');
        Enrolment := EnrolmentMgt.Enrol('C3', 'S3');
        EnrolmentMgt.Cancel(Enrolment);

        Enrolment := EnrolmentMgt.Enrol('C3', 'S3');

        Assert.AreEqual(Enrolment.Status::Requested, Enrolment.Status, 'Re-enrolment must be allowed.');
    end;

    [Test]
    procedure ConfirmFailsWhenCourseIsFull()
    var
        First: Record "GBC Enrolment";
        Second: Record "GBC Enrolment";
    begin
        CreateCourse('C4', 1);
        CreateStudent('S4');
        CreateStudent('S5');
        First := EnrolmentMgt.Enrol('C4', 'S4');
        Second := EnrolmentMgt.Enrol('C4', 'S5');
        EnrolmentMgt.Confirm(First);

        asserterror EnrolmentMgt.Confirm(Second);

        Assert.ExpectedError('is full');
    end;

    local procedure CreateCourse(CourseCode: Code[20]; Capacity: Integer)
    var
        Course: Record "GBC Course";
    begin
        Course.Init();
        Course."Code" := CourseCode;
        Course.Capacity := Capacity;
        Course.Insert(true);
    end;

    local procedure CreateStudent(StudentNo: Code[20])
    var
        Student: Record "GBC Student";
    begin
        Student.Init();
        Student."No." := StudentNo;
        Student.Insert(true);
    end;
}

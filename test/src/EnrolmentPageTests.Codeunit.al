codeunit 50102 "GBC Enrolment Page Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";

    [Test]
    [HandlerFunctions('NewEnrolmentHandler,YesHandler')]
    procedure EnrolConfirmAndCancelFromPage()
    var
        Course: Record "GBC Course";
        Student: Record "GBC Student";
        EnrolmentList: TestPage "GBC Enrolment List";
    begin
        Course."Code" := 'P1';
        Course.Capacity := 1;
        Course.Insert(true);
        Student."No." := 'PS1';
        Student.Insert(true);
        EnrolmentList.OpenView();

        EnrolmentList.NewEnrolment.Invoke();
        EnrolmentList.First();
        EnrolmentList.Status.AssertEquals("GBC Enrolment Status"::Requested);

        EnrolmentList.Confirm.Invoke();
        EnrolmentList.Status.AssertEquals("GBC Enrolment Status"::Confirmed);

        EnrolmentList.CancelEnrolment.Invoke();
        EnrolmentList.Status.AssertEquals("GBC Enrolment Status"::Cancelled);
    end;

    [ModalPageHandler]
    procedure NewEnrolmentHandler(var NewEnrolment: TestPage "GBC New Enrolment")
    begin
        NewEnrolment.CourseCodeField.SetValue('P1');
        NewEnrolment.StudentNoField.SetValue('PS1');
        NewEnrolment.OK().Invoke();
    end;

    [ConfirmHandler]
    procedure YesHandler(Question: Text[1024]; var Reply: Boolean)
    begin
        Assert.IsTrue(Question.Contains('Cancel this enrolment'), 'Unexpected question.');
        Reply := true;
    end;
}

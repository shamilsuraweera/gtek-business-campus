codeunit 50104 "GBC Assessment Page Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('ScoreHandler')]
    procedure RecordAttendanceAndResultFromPages()
    var
        Course: Record "GBC Course";
        Student: Record "GBC Student";
        ClassSession: Record "GBC Class Session";
        Enrolment: Record "GBC Enrolment";
        EnrolmentMgt: Codeunit "GBC Enrolment Mgt.";
        EnrolmentList: TestPage "GBC Enrolment List";
        AttendancePage: TestPage "GBC Attendance";
    begin
        Course."Code" := 'AP1';
        Course.Capacity := 1;
        Course."Pass Mark" := 50;
        Course."Min. Attendance %" := 100;
        Course.Insert(true);
        Student."No." := 'APS1';
        Student.Insert(true);
        ClassSession."Course Code" := 'AP1';
        ClassSession."Session No." := 1;
        ClassSession.Insert(true);
        Enrolment := EnrolmentMgt.Enrol('AP1', 'APS1');
        EnrolmentMgt.Confirm(Enrolment);

        EnrolmentList.OpenView();
        EnrolmentList.GoToRecord(Enrolment);
        AttendancePage.Trap();
        EnrolmentList.Attendance.Invoke();
        AttendancePage.New();
        AttendancePage."Session No.".SetValue(1);
        AttendancePage.Present.SetValue(true);
        AttendancePage.Close();

        EnrolmentList.EnterScore.Invoke();
        EnrolmentList.FinaliseResult.Invoke();

        EnrolmentList.Result.AssertEquals("GBC Course Result"::Passed);
    end;

    [ModalPageHandler]
    procedure ScoreHandler(var EnterScore: TestPage "GBC Enter Score")
    begin
        EnterScore.ScoreField.SetValue(80);
        EnterScore.OK().Invoke();
    end;
}

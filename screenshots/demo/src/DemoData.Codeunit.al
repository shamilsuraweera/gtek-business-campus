/// Sample records so the screenshots are not empty. Only for the throwaway CI container.
codeunit 50200 "GBC Demo Data"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        Course: Record "GBC Course";
        Confirmed: Record "GBC Enrolment";
        EnrolmentMgt: Codeunit "GBC Enrolment Mgt.";
        AssessmentMgt: Codeunit "GBC Assessment Mgt.";
    begin
        if not Course.IsEmpty() then
            exit;

        // Free courses, so confirming needs no customer or G/L setup.
        CreateCourse('AL101', 'Introduction to AL', 25);
        CreateCourse('BC201', 'Business Central Finance', 20);
        CreateStudent('S001', 'Amal Perera');
        CreateStudent('S002', 'Nimali Silva');
        CreateStudent('S003', 'Kasun Fernando');
        CreateSession('AL101', 1, 'Tables and pages');
        CreateSession('AL101', 2, 'Codeunits and events');

        Confirmed := EnrolmentMgt.Enrol('AL101', 'S001');
        EnrolmentMgt.Confirm(Confirmed);
        AssessmentMgt.MarkAttendance(Confirmed, 1, true);
        AssessmentMgt.MarkAttendance(Confirmed, 2, true);
        AssessmentMgt.EnterScore(Confirmed, 82);
        AssessmentMgt.FinaliseResult(Confirmed);

        Confirmed := EnrolmentMgt.Enrol('AL101', 'S002');
        EnrolmentMgt.Confirm(Confirmed);
        AssessmentMgt.MarkAttendance(Confirmed, 1, true);

        EnrolmentMgt.Enrol('BC201', 'S003');
    end;

    local procedure CreateCourse(CourseCode: Code[20]; CourseName: Text[100]; Capacity: Integer)
    var
        Course: Record "GBC Course";
    begin
        Course."Code" := CourseCode;
        Course.Name := CourseName;
        Course.Capacity := Capacity;
        Course."Pass Mark" := 50;
        Course."Min. Attendance %" := 75;
        Course.Insert(true);
    end;

    local procedure CreateStudent(StudentNo: Code[20]; StudentName: Text[100])
    var
        Student: Record "GBC Student";
    begin
        Student."No." := StudentNo;
        Student.Name := StudentName;
        Student.Insert(true);
    end;

    local procedure CreateSession(CourseCode: Code[20]; SessionNo: Integer; Topic: Text[100])
    var
        ClassSession: Record "GBC Class Session";
    begin
        ClassSession."Course Code" := CourseCode;
        ClassSession."Session No." := SessionNo;
        ClassSession."Session Date" := WorkDate();
        ClassSession.Description := Topic;
        ClassSession.Insert(true);
    end;
}

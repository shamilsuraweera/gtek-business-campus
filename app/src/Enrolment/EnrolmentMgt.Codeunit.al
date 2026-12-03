codeunit 50000 "GBC Enrolment Mgt."
{
    var
        CourseFeeMgt: Codeunit "GBC Course Fee Mgt.";
        AlreadyEnrolledErr: Label 'Student %1 is already enrolled in course %2.', Comment = '%1 = Student No., %2 = Course Code';
        CourseFullErr: Label 'Course %1 is full.', Comment = '%1 = Course Code';

    procedure Enrol(CourseCode: Code[20]; StudentNo: Code[20]) Enrolment: Record "GBC Enrolment"
    var
        Course: Record "GBC Course";
        Student: Record "GBC Student";
    begin
        Course.Get(CourseCode);
        Student.Get(StudentNo);
        CheckNotAlreadyEnrolled(CourseCode, StudentNo);

        Enrolment.Init();
        Enrolment."Course Code" := CourseCode;
        Enrolment."Student No." := StudentNo;
        Enrolment.Status := Enrolment.Status::Requested;
        Enrolment."Enrolment Date" := WorkDate();
        Enrolment.Insert(true);
    end;

    procedure Confirm(var Enrolment: Record "GBC Enrolment")
    begin
        Enrolment.TestField(Status, Enrolment.Status::Requested);
        CheckCapacity(Enrolment."Course Code");

        Enrolment."Sales Invoice No." := CourseFeeMgt.CreateInvoice(Enrolment);
        Enrolment.Status := Enrolment.Status::Confirmed;
        Enrolment.Modify(true);
    end;

    procedure Cancel(var Enrolment: Record "GBC Enrolment")
    begin
        if Enrolment.Status = Enrolment.Status::Cancelled then
            Enrolment.FieldError(Status);

        CourseFeeMgt.RemoveInvoice(Enrolment);
        Enrolment.Status := Enrolment.Status::Cancelled;
        Enrolment.Result := Enrolment.Result::" ";
        Enrolment.Modify(true);
    end;

    local procedure CheckNotAlreadyEnrolled(CourseCode: Code[20]; StudentNo: Code[20])
    var
        Enrolment: Record "GBC Enrolment";
    begin
        Enrolment.SetRange("Course Code", CourseCode);
        Enrolment.SetRange("Student No.", StudentNo);
        Enrolment.SetFilter(Status, '<>%1', Enrolment.Status::Cancelled);
        if not Enrolment.IsEmpty() then
            Error(AlreadyEnrolledErr, StudentNo, CourseCode);
    end;

    local procedure CheckCapacity(CourseCode: Code[20])
    var
        Course: Record "GBC Course";
        Enrolment: Record "GBC Enrolment";
    begin
        // Lock the course so two users cannot take the last place at the same time.
        Course.LockTable();
        Course.Get(CourseCode);
        Enrolment.SetRange("Course Code", CourseCode);
        Enrolment.SetRange(Status, Enrolment.Status::Confirmed);
        if Enrolment.Count() >= Course.Capacity then
            Error(CourseFullErr, CourseCode);
    end;
}

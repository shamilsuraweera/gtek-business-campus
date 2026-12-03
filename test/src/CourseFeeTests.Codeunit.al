codeunit 50101 "GBC Course Fee Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit "Library Assert";
        LibrarySales: Codeunit "Library - Sales";
        LibraryERM: Codeunit "Library - ERM";
        EnrolmentMgt: Codeunit "GBC Enrolment Mgt.";

    [Test]
    procedure ConfirmCreatesSalesInvoiceForFee()
    var
        Customer: Record Customer;
        SalesLine: Record "Sales Line";
        Enrolment: Record "GBC Enrolment";
    begin
        SetupFeeAccount();
        LibrarySales.CreateCustomer(Customer);
        CreateCourse('F1', 2500);
        CreateStudent('FS1', Customer."No.");
        Enrolment := EnrolmentMgt.Enrol('F1', 'FS1');

        EnrolmentMgt.Confirm(Enrolment);

        SalesLine.Get(SalesLine."Document Type"::Invoice, Enrolment."Sales Invoice No.", 10000);
        Assert.AreEqual(Customer."No.", SalesLine."Sell-to Customer No.", 'Wrong customer.');
        Assert.AreEqual(2500, SalesLine."Unit Price", 'Wrong fee.');
    end;

    [Test]
    procedure ConfirmFreeCourseCreatesNoInvoice()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        CreateCourse('F2', 0);
        CreateStudent('FS2', '');
        Enrolment := EnrolmentMgt.Enrol('F2', 'FS2');

        EnrolmentMgt.Confirm(Enrolment);

        Assert.AreEqual('', Enrolment."Sales Invoice No.", 'A free course must not be invoiced.');
    end;

    [Test]
    procedure ConfirmFailsWhenStudentHasNoCustomer()
    var
        Enrolment: Record "GBC Enrolment";
    begin
        SetupFeeAccount();
        CreateCourse('F3', 100);
        CreateStudent('FS3', '');
        Enrolment := EnrolmentMgt.Enrol('F3', 'FS3');

        asserterror EnrolmentMgt.Confirm(Enrolment);

        Assert.ExpectedError('Customer No.');
    end;

    local procedure SetupFeeAccount()
    var
        Setup: Record "GBC LMS Setup";
    begin
        if not Setup.Get() then
            Setup.Insert();
        Setup."Course Fee G/L Account No." := LibraryERM.CreateGLAccountWithSalesSetup();
        Setup.Modify();
    end;

    local procedure CreateCourse(CourseCode: Code[20]; Fee: Decimal)
    var
        Course: Record "GBC Course";
    begin
        Course.Init();
        Course."Code" := CourseCode;
        Course.Capacity := 10;
        Course.Fee := Fee;
        Course.Insert(true);
    end;

    local procedure CreateStudent(StudentNo: Code[20]; CustomerNo: Code[20])
    var
        Student: Record "GBC Student";
    begin
        Student.Init();
        Student."No." := StudentNo;
        Student."Customer No." := CustomerNo;
        Student.Insert(true);
    end;
}

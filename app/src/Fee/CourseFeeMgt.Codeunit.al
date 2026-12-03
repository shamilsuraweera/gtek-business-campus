codeunit 50001 "GBC Course Fee Mgt."
{
    /// Creates an unposted sales invoice for the course fee and returns its number.
    /// Returns an empty number for a free course.
    procedure CreateInvoice(Enrolment: Record "GBC Enrolment"): Code[20]
    var
        Course: Record "GBC Course";
        Student: Record "GBC Student";
        Setup: Record "GBC LMS Setup";
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
    begin
        Course.Get(Enrolment."Course Code");
        if Course.Fee = 0 then
            exit('');

        Student.Get(Enrolment."Student No.");
        Student.TestField("Customer No.");
        Setup.Get();
        Setup.TestField("Course Fee G/L Account No.");

        SalesHeader.Init();
        SalesHeader.Validate("Document Type", SalesHeader."Document Type"::Invoice);
        SalesHeader.Insert(true);
        SalesHeader.Validate("Sell-to Customer No.", Student."Customer No.");
        SalesHeader.Modify(true);

        SalesLine.Init();
        SalesLine.Validate("Document Type", SalesHeader."Document Type");
        SalesLine.Validate("Document No.", SalesHeader."No.");
        SalesLine."Line No." := 10000;
        SalesLine.Validate(Type, SalesLine.Type::"G/L Account");
        SalesLine.Validate("No.", Setup."Course Fee G/L Account No.");
        SalesLine.Validate(Quantity, 1);
        SalesLine.Validate("Unit Price", Course.Fee);
        SalesLine.Insert(true);

        exit(SalesHeader."No.");
    end;
}

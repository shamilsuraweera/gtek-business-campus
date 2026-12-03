codeunit 50001 "GBC Course Fee Mgt."
{
    var
        InvoicePostedErr: Label 'Invoice %1 has been posted as %2. This enrolment cannot be cancelled here.', Comment = '%1 = unposted invoice no., %2 = posted invoice no.';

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

    /// Deletes the enrolment's unposted invoice. Fails if the invoice has been posted.
    procedure RemoveInvoice(var Enrolment: Record "GBC Enrolment")
    var
        SalesHeader: Record "Sales Header";
        SalesInvoiceHeader: Record "Sales Invoice Header";
    begin
        if Enrolment."Sales Invoice No." = '' then
            exit;

        SalesInvoiceHeader.SetRange("Pre-Assigned No.", Enrolment."Sales Invoice No.");
        if SalesInvoiceHeader.FindFirst() then
            Error(InvoicePostedErr, Enrolment."Sales Invoice No.", SalesInvoiceHeader."No.");

        if SalesHeader.Get(SalesHeader."Document Type"::Invoice, Enrolment."Sales Invoice No.") then
            SalesHeader.Delete(true);
        Enrolment."Sales Invoice No." := '';
    end;
}

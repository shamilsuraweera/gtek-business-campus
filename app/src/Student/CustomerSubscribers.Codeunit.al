codeunit 50003 "GBC Customer Subscribers"
{
    var
        LinkedToStudentErr: Label 'Customer %1 is linked to student %2 and cannot be deleted.', Comment = '%1 = Customer No., %2 = Student No.';

    [EventSubscriber(ObjectType::Table, Database::Customer, OnBeforeDeleteEvent, '', false, false)]
    local procedure BlockDeletingStudentCustomer(var Rec: Record Customer; RunTrigger: Boolean)
    var
        Student: Record "GBC Student";
    begin
        if Rec.IsTemporary() or not RunTrigger then
            exit;

        Student.SetRange("Customer No.", Rec."No.");
        if Student.FindFirst() then
            Error(LinkedToStudentErr, Rec."No.", Student."No.");
    end;
}

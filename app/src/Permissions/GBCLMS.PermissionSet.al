permissionset 50000 "GBC LMS"
{
    Caption = 'GBC LMS';
    Assignable = true;

    Permissions =
        tabledata "GBC Course" = RIMD,
        tabledata "GBC Student" = RIMD,
        tabledata "GBC Enrolment" = RIMD,
        tabledata "GBC LMS Setup" = RIMD,
        tabledata "GBC Class Session" = RIMD,
        tabledata "GBC Attendance" = RIMD,
        table "GBC Class Session" = X,
        table "GBC Attendance" = X,
        table "GBC Course" = X,
        table "GBC Student" = X,
        table "GBC Enrolment" = X,
        table "GBC LMS Setup" = X,
        page "GBC Course List" = X,
        page "GBC Course Card" = X,
        page "GBC Student List" = X,
        page "GBC Student Card" = X,
        page "GBC LMS Setup" = X,
        page "GBC Enrolment List" = X,
        page "GBC New Enrolment" = X,
        codeunit "GBC Enrolment Mgt." = X,
        codeunit "GBC Course Fee Mgt." = X,
        page "GBC Class Sessions" = X,
        page "GBC Attendance" = X,
        page "GBC Enter Score" = X,
        codeunit "GBC Assessment Mgt." = X,
        codeunit "GBC Customer Subscribers" = X,
        page "GBC Attendance Sheet" = X;
}

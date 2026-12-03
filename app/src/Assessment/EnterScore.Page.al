page 50009 "GBC Enter Score"
{
    Caption = 'Enter Score';
    PageType = StandardDialog;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(ScoreField; Score)
            {
                Caption = 'Score';
                ToolTip = 'Specifies a score from 0 to 100.';
                MinValue = 0;
                MaxValue = 100;
            }
        }
    }

    var
        Score: Decimal;

    procedure SetScore(NewScore: Decimal)
    begin
        Score := NewScore;
    end;

    procedure GetScore(): Decimal
    begin
        exit(Score);
    end;
}

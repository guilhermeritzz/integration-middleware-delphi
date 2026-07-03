unit Integration.RetryPolicy;

interface

uses
  Integration.Types;

type
  TIntegrationRetryPolicy = class
  public
    class function CanRetry(const pItem: TIntegrationItem): Boolean;
    class procedure RegisterAttempt(var pItem: TIntegrationItem);
  end;

implementation

{ TIntegrationRetryPolicy }

class function TIntegrationRetryPolicy.CanRetry(const pItem: TIntegrationItem): Boolean;
begin
  Result := pItem.AttemptCount < pItem.MaxRetries;
end;

class procedure TIntegrationRetryPolicy.RegisterAttempt(var pItem: TIntegrationItem);
begin
  Inc(pItem.AttemptCount);
end;

end.

unit Integration.MockClient;

interface

type
  TMockIntegrationClient = class
  public
    class function Send(const pEndpoint, pPayload: string): Boolean;
  end;

implementation

uses
  Winapi.Windows,
  Integration.Settings;

class function TMockIntegrationClient.Send(const pEndpoint, pPayload: string): Boolean;
var
  lSettings: TMiddlewareSettings;
begin
  lSettings := TIntegrationSettings.Current;
  Sleep(lSettings.RequestDelayMs);
  Result := Random(100) < lSettings.SuccessRate;
end;

end.

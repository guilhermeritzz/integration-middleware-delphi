unit Integration.Logger;

interface

type
  TIntegrationLogger = class
  public
    class procedure Info(const pMessage: string);
    class procedure Error(const pMessage: string);
  end;

implementation

uses
  System.SysUtils,
  System.SyncObjs,
  Integration.Settings;

var
  g_CriticalLog: TCriticalSection;

{ TIntegrationLogger }

class procedure TIntegrationLogger.Info(const pMessage: string);
var
  lSettings: TMiddlewareSettings;
begin
  lSettings := TIntegrationSettings.Current;

  if not lSettings.LoggingEnabled then
    Exit;

  if not lSettings.LogToConsole then
    Exit;

  g_CriticalLog.Acquire;
  try
    Writeln(Format('[INFO] %s - %s', [FormatDateTime('yyyy-mm-dd hh:nn:ss', Now), pMessage]));
  finally
    g_CriticalLog.Release;
  end;
end;

class procedure TIntegrationLogger.Error(const pMessage: string);
var
  lSettings: TMiddlewareSettings;
begin
  lSettings := TIntegrationSettings.Current;

  if not lSettings.LoggingEnabled then
    Exit;

  if not lSettings.LogToConsole then
    Exit;

  g_CriticalLog.Acquire;
  try
    Writeln(Format('[ERROR] %s - %s', [FormatDateTime('yyyy-mm-dd hh:nn:ss', Now), pMessage]));
  finally
    g_CriticalLog.Release;
  end;
end;

initialization
  g_CriticalLog := TCriticalSection.Create;

finalization
  g_CriticalLog.Free;

end.

unit Integration.Settings;

interface

type
  TMiddlewareSettings = record
    WorkerCount: Integer;
    TotalItems: Integer;
    MaxRetries: Integer;
    QueuePollIntervalMs: Integer;
    Endpoint: string;
    RequestDelayMs: Integer;
    SuccessRate: Integer;
    LoggingEnabled: Boolean;
    LogToConsole: Boolean;
  end;

  TIntegrationSettings = class
  strict private
    class var FSettings: TMiddlewareSettings;
    class function GetIniFilePath: string;
    class procedure ApplyDefaults;
    class procedure ValidateSettings;
    class procedure CreateDefaultIniFile(const pFilePath: string);
  public
    class procedure Load;
    class function Current: TMiddlewareSettings;
    class function IniFilePath: string;
  end;

implementation

uses
  System.SysUtils,
  System.IniFiles;

{ TIntegrationSettings }

class procedure TIntegrationSettings.ApplyDefaults;
begin
  FSettings.WorkerCount := 3;
  FSettings.TotalItems := 10;
  FSettings.MaxRetries := 3;
  FSettings.QueuePollIntervalMs := 200;
  FSettings.Endpoint := '/mock/integrations';
  FSettings.RequestDelayMs := 500;
  FSettings.SuccessRate := 70;
  FSettings.LoggingEnabled := True;
  FSettings.LogToConsole := True;
end;

class procedure TIntegrationSettings.CreateDefaultIniFile(const pFilePath: string);
var
  lIni: TIniFile;
begin
  lIni := TIniFile.Create(pFilePath);
  try
    lIni.WriteInteger('Middleware', 'WorkerCount', FSettings.WorkerCount);
    lIni.WriteInteger('Middleware', 'TotalItems', FSettings.TotalItems);
    lIni.WriteInteger('Middleware', 'MaxRetries', FSettings.MaxRetries);
    lIni.WriteInteger('Middleware', 'QueuePollIntervalMs', FSettings.QueuePollIntervalMs);

    lIni.WriteString('MockClient', 'Endpoint', FSettings.Endpoint);
    lIni.WriteInteger('MockClient', 'RequestDelayMs', FSettings.RequestDelayMs);
    lIni.WriteInteger('MockClient', 'SuccessRate', FSettings.SuccessRate);

    lIni.WriteBool('Logging', 'Enabled', FSettings.LoggingEnabled);
    lIni.WriteBool('Logging', 'LogToConsole', FSettings.LogToConsole);
  finally
    lIni.Free;
  end;
end;

class function TIntegrationSettings.Current: TMiddlewareSettings;
begin
  Result := FSettings;
end;

class function TIntegrationSettings.GetIniFilePath: string;
begin
  Result := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'middleware.ini';
end;

class function TIntegrationSettings.IniFilePath: string;
begin
  Result := GetIniFilePath;
end;

class procedure TIntegrationSettings.Load;
var
  lIni: TIniFile;
  lIniPath: string;
begin
  ApplyDefaults;

  lIniPath := GetIniFilePath;

  if not FileExists(lIniPath) then
    CreateDefaultIniFile(lIniPath);

  lIni := TIniFile.Create(lIniPath);
  try
    FSettings.WorkerCount := lIni.ReadInteger('Middleware', 'WorkerCount', FSettings.WorkerCount);
    FSettings.TotalItems := lIni.ReadInteger('Middleware', 'TotalItems', FSettings.TotalItems);
    FSettings.MaxRetries := lIni.ReadInteger('Middleware', 'MaxRetries', FSettings.MaxRetries);
    FSettings.QueuePollIntervalMs := lIni.ReadInteger('Middleware', 'QueuePollIntervalMs', FSettings.QueuePollIntervalMs);

    FSettings.Endpoint := lIni.ReadString('MockClient', 'Endpoint', FSettings.Endpoint);
    FSettings.RequestDelayMs := lIni.ReadInteger('MockClient', 'RequestDelayMs', FSettings.RequestDelayMs);
    FSettings.SuccessRate := lIni.ReadInteger('MockClient', 'SuccessRate', FSettings.SuccessRate);

    FSettings.LoggingEnabled := lIni.ReadBool('Logging', 'Enabled', FSettings.LoggingEnabled);
    FSettings.LogToConsole := lIni.ReadBool('Logging', 'LogToConsole', FSettings.LogToConsole);
  finally
    lIni.Free;
  end;

  ValidateSettings;
end;

class procedure TIntegrationSettings.ValidateSettings;
begin
  if FSettings.WorkerCount < 1 then
    FSettings.WorkerCount := 1;

  if FSettings.TotalItems < 1 then
    FSettings.TotalItems := 1;

  if FSettings.MaxRetries < 0 then
    FSettings.MaxRetries := 0;

  if FSettings.QueuePollIntervalMs < 10 then
    FSettings.QueuePollIntervalMs := 10;

  if FSettings.RequestDelayMs < 0 then
    FSettings.RequestDelayMs := 0;

  if FSettings.SuccessRate < 0 then
    FSettings.SuccessRate := 0
  else if FSettings.SuccessRate > 100 then
    FSettings.SuccessRate := 100;

  if Trim(FSettings.Endpoint) = EmptyStr then
    FSettings.Endpoint := '/mock/integrations';
end;

end.

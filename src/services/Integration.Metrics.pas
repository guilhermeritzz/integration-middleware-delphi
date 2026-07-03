unit Integration.Metrics;

interface

type
  TIntegrationMetrics = class
  strict private
    class var
      FTotal: Integer;
    class var
      FSuccess: Integer;
    class var
      FFailed: Integer;
    class var
      FRetries: Integer;
    class var
      FActiveProcessing: Integer;
    class var
      FLock: TObject;
  public
    class constructor Create;
    class destructor Destroy;

    class procedure Reset;

    class procedure SetTotal(const pValue: Integer);

    class procedure IncrementSuccess;
    class procedure IncrementFailed;
    class procedure IncrementRetries;

    class procedure IncrementActive;
    class procedure DecrementActive;

    class function GetTotal: Integer;
    class function GetSuccess: Integer;
    class function GetFailed: Integer;
    class function GetRetries: Integer;
    class function GetActive: Integer;
    class function IsProcessingFinished: Boolean;
  end;

implementation

uses
  System.SysUtils, System.SyncObjs;

{ TIntegrationMetrics }

class constructor TIntegrationMetrics.Create;
begin
  FLock := TObject.Create;
  Reset;
end;

class destructor TIntegrationMetrics.Destroy;
begin
  FLock.Free;
end;

class procedure TIntegrationMetrics.Reset;
begin
  TMonitor.Enter(FLock);
  try
    FTotal := 0;
    FSuccess := 0;
    FFailed := 0;
    FRetries := 0;
    FActiveProcessing := 0;
  finally
    TMonitor.Exit(FLock);
  end;
end;

class procedure TIntegrationMetrics.SetTotal(const pValue: Integer);
begin
  TMonitor.Enter(FLock);
  try
    FTotal := pValue;
  finally
    TMonitor.Exit(FLock);
  end;
end;

class procedure TIntegrationMetrics.IncrementSuccess;
begin
  TMonitor.Enter(FLock);
  try
    Inc(FSuccess);
  finally
    TMonitor.Exit(FLock);
  end;
end;

class procedure TIntegrationMetrics.IncrementFailed;
begin
  TMonitor.Enter(FLock);
  try
    Inc(FFailed);
  finally
    TMonitor.Exit(FLock);
  end;
end;

class procedure TIntegrationMetrics.IncrementRetries;
begin
  TMonitor.Enter(FLock);
  try
    Inc(FRetries);
  finally
    TMonitor.Exit(FLock);
  end;
end;

class procedure TIntegrationMetrics.IncrementActive;
begin
  TMonitor.Enter(FLock);
  try
    Inc(FActiveProcessing);
  finally
    TMonitor.Exit(FLock);
  end;
end;

class procedure TIntegrationMetrics.DecrementActive;
begin
  TMonitor.Enter(FLock);
  try
    Dec(FActiveProcessing);
  finally
    TMonitor.Exit(FLock);
  end;
end;

class function TIntegrationMetrics.GetTotal: Integer;
begin
  TMonitor.Enter(FLock);
  try
    Result := FTotal;
  finally
    TMonitor.Exit(FLock);
  end;
end;

class function TIntegrationMetrics.GetSuccess: Integer;
begin
  TMonitor.Enter(FLock);
  try
    Result := FSuccess;
  finally
    TMonitor.Exit(FLock);
  end;
end;

class function TIntegrationMetrics.GetFailed: Integer;
begin
  TMonitor.Enter(FLock);
  try
    Result := FFailed;
  finally
    TMonitor.Exit(FLock);
  end;
end;

class function TIntegrationMetrics.GetRetries: Integer;
begin
  TMonitor.Enter(FLock);
  try
    Result := FRetries;
  finally
    TMonitor.Exit(FLock);
  end;
end;

class function TIntegrationMetrics.GetActive: Integer;
begin
  TMonitor.Enter(FLock);
  try
    Result := FActiveProcessing;
  finally
    TMonitor.Exit(FLock);
  end;
end;

class function TIntegrationMetrics.IsProcessingFinished: Boolean;
begin
  TMonitor.Enter(FLock);
  try
    Result := (FSuccess + FFailed) >= FTotal;
  finally
    TMonitor.Exit(FLock);
  end;
end;

end.


unit Integration.Manager;

interface

type
  TIntegrationManager = class
  public
    class procedure RunDemo;
  end;

implementation

uses
  System.SysUtils,
  System.DateUtils,
  Integration.Types,
  Integration.Queue,
  Integration.Worker,
  Integration.Logger,
  Integration.Metrics,
  Integration.Settings;

{ TIntegrationManager }

class procedure TIntegrationManager.RunDemo;
var
  lQueue: TIntegrationQueue;
  lWorkers: array of TIntegrationWorker;
  lItem: TIntegrationItem;
  lStartTime: TDateTime;
  lElapsedMs: Int64;
  lSettings: TMiddlewareSettings;
  I: Integer;
begin
  Randomize;
  lStartTime := Now;
  lSettings := TIntegrationSettings.Current;

  TIntegrationMetrics.Reset;
  TIntegrationMetrics.SetTotal(lSettings.TotalItems);

  TIntegrationLogger.Info('Starting integration middleware demo...');
  TIntegrationLogger.Info(Format('Configuration file: %s', [TIntegrationSettings.IniFilePath]));
  TIntegrationLogger.Info(
    Format(
      'Workers=%d | TotalItems=%d | MaxRetries=%d | QueuePollIntervalMs=%d',
      [
        lSettings.WorkerCount,
        lSettings.TotalItems,
        lSettings.MaxRetries,
        lSettings.QueuePollIntervalMs
      ]
    )
  );
  TIntegrationLogger.Info(
    Format(
      'Endpoint=%s | RequestDelayMs=%d | SuccessRate=%d',
      [
        lSettings.Endpoint,
        lSettings.RequestDelayMs,
        lSettings.SuccessRate
      ]
    )
  );

  lQueue := TIntegrationQueue.Create;
  try
    for I := 1 to lSettings.TotalItems do
    begin
      lItem.Id := Format('ITEM-%.4d', [I]);
      lItem.Endpoint := lSettings.Endpoint;
      lItem.Payload := Format('{ "orderId": %d }', [I]);
      lItem.AttemptCount := 0;
      lItem.MaxRetries := lSettings.MaxRetries;
      lItem.Status := isPending;
      lItem.LastError := EmptyStr;

      lQueue.Enqueue(lItem);
    end;

    SetLength(lWorkers, lSettings.WorkerCount);

    for I := 0 to High(lWorkers) do
    begin
      lWorkers[I] := TIntegrationWorker.Create(I + 1, lQueue);
      lWorkers[I].Start;
    end;

    while not TIntegrationMetrics.IsProcessingFinished do
      Sleep(300);

    for I := 0 to High(lWorkers) do
    begin
      lWorkers[I].Terminate;
      lWorkers[I].WaitFor;
      lWorkers[I].Free;
    end;

    lElapsedMs := MilliSecondsBetween(Now, lStartTime);

    TIntegrationLogger.Info('Processing finished.');
    TIntegrationLogger.Info(Format('Total   : %d', [TIntegrationMetrics.GetTotal]));
    TIntegrationLogger.Info(Format('Success : %d', [TIntegrationMetrics.GetSuccess]));
    TIntegrationLogger.Info(Format('Failed  : %d', [TIntegrationMetrics.GetFailed]));
    TIntegrationLogger.Info(Format('Retries : %d', [TIntegrationMetrics.GetRetries]));
    TIntegrationLogger.Info(Format('Elapsed : %d ms', [lElapsedMs]));
  finally
    lQueue.Free;
  end;
end;

end.

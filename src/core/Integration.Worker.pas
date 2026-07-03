unit Integration.Worker;

interface

uses
  System.Classes, Integration.Queue;

type
  TIntegrationWorker = class(TThread)
  private
    FWorkerId: Integer;
    FQueue: TIntegrationQueue;
  protected
    procedure Execute; override;
  public
    constructor Create(pWorkerId: Integer; pQueue: TIntegrationQueue);
  end;

implementation

uses
  System.SysUtils,
  Winapi.Windows,
  Integration.Types,
  Integration.Logger,
  Integration.RetryPolicy,
  Integration.Metrics,
  Integration.MockClient,
  Integration.Settings;

constructor TIntegrationWorker.Create(pWorkerId: Integer; pQueue: TIntegrationQueue);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FWorkerId := pWorkerId;
  FQueue := pQueue;
end;

procedure TIntegrationWorker.Execute;
var
  lItem: TIntegrationItem;
  lSettings: TMiddlewareSettings;
begin
  lSettings := TIntegrationSettings.Current;

  TIntegrationLogger.Info(Format('Worker %d started.', [FWorkerId]));

  while not Terminated do
  begin
    if FQueue.TryDequeue(lItem) then
    begin
      TIntegrationMetrics.IncrementActive;
      try
        lItem.Status := isProcessing;

        TIntegrationLogger.Info(
          Format(
            'Worker %d processing item %s (attempt %d/%d)',
            [FWorkerId, lItem.Id, lItem.AttemptCount + 1, lItem.MaxRetries]
          )
        );

        if TMockIntegrationClient.Send(lItem.Endpoint, lItem.Payload) then
        begin
          lItem.Status := isSuccess;
          TIntegrationMetrics.IncrementSuccess;
          TIntegrationLogger.Info(
            Format('Worker %d processed item %s successfully.', [FWorkerId, lItem.Id])
          );
        end
        else
        begin
          lItem.LastError := 'Simulated integration failure.';

          if TIntegrationRetryPolicy.CanRetry(lItem) then
          begin
            TIntegrationRetryPolicy.RegisterAttempt(lItem);
            lItem.Status := isPending;

            TIntegrationMetrics.IncrementRetries;
            FQueue.Enqueue(lItem);

            TIntegrationLogger.Error(
              Format(
                'Worker %d failed item %s. Requeued for retry (%d/%d).',
                [FWorkerId, lItem.Id, lItem.AttemptCount, lItem.MaxRetries]
              )
            );
          end
          else
          begin
            lItem.Status := isFailed;
            TIntegrationMetrics.IncrementFailed;
            TIntegrationLogger.Error(
              Format(
                'Worker %d failed item %s permanently after %d attempts: %s',
                [FWorkerId, lItem.Id, lItem.AttemptCount, lItem.LastError]
              )
            );
          end;
        end;
      except
        on E: Exception do
        begin
          TIntegrationMetrics.IncrementFailed;
          TIntegrationLogger.Error(
            Format('Worker %d exception on item %s: %s', [FWorkerId, lItem.Id, E.Message])
          );
        end;
      end;

      TIntegrationMetrics.DecrementActive;
    end
    else
      Sleep(lSettings.QueuePollIntervalMs);
  end;

  TIntegrationLogger.Info(Format('Worker %d stopped.', [FWorkerId]));
end;

end.

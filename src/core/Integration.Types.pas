unit Integration.Types;

interface

type
  TIntegrationStatus = (isPending, isProcessing, isSuccess, isFailed);

  TIntegrationItem = record
    Id: string;
    Endpoint: string;
    Payload: string;
    AttemptCount: Integer;
    MaxRetries: Integer;
    Status: TIntegrationStatus;
    LastError: string;
  end;

implementation

end.

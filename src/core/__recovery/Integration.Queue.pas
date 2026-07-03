unit Integration.Queue;

interface

uses
  System.Generics.Collections, System.SyncObjs, Integration.Types;

type
  TIntegrationQueue = class
  private
    FCriticalSection: TCriticalSection;
    FQueue: TQueue<TIntegrationItem>;
  public
    constructor Create;                                      f
    destructor Destroy; override;

    procedure Enqueue(const pItem: TIntegrationItem);
    function TryDequeue(out pItem: TIntegrationItem): Boolean;
    function Count: Integer;
    function IsEmpty: Boolean;
  end;

implementation

{ TIntegrationQueue }

constructor TIntegrationQueue.Create;
begin
  inherited Create;
  FCriticalSection := TCriticalSection.Create;
  FQueue := TQueue<TIntegrationItem>.Create;
end;

destructor TIntegrationQueue.Destroy;
begin
  FQueue.Free;
  FCriticalSection.Free;
  inherited Destroy;
end;

procedure TIntegrationQueue.Enqueue(const pItem: TIntegrationItem);
begin
  FCriticalSection.Acquire;
  try
    FQueue.Enqueue(pItem);
  finally
    FCriticalSection.Release;
  end;
end;

function TIntegrationQueue.TryDequeue(out pItem: TIntegrationItem): Boolean;
begin
  Result := False;

  FCriticalSection.Acquire;
  try
    if FQueue.Count > 0 then
    begin
      pItem := FQueue.Dequeue;
      Result := True;
    end;
  finally
    FCriticalSection.Release;
  end;
end;

function TIntegrationQueue.Count: Integer;
begin
  FCriticalSection.Acquire;
  try
    Result := FQueue.Count;
  finally
    FCriticalSection.Release;
  end;
end;

function TIntegrationQueue.IsEmpty: Boolean;
begin
  Result := Count = 0;
end;

end.

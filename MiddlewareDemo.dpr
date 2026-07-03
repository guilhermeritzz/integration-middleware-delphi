program MiddlewareDemo;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  Integration.Types in 'src\core\Integration.Types.pas',
  Integration.Queue in 'src\core\Integration.Queue.pas',
  Integration.Worker in 'src\core\Integration.Worker.pas',
  Integration.Manager in 'src\core\Integration.Manager.pas',
  Integration.RetryPolicy in 'src\core\Integration.RetryPolicy.pas',
  Integration.Logger in 'src\services\Integration.Logger.pas',
  Integration.Metrics in 'src\services\Integration.Metrics.pas',
  Integration.MockClient in 'src\services\Integration.MockClient.pas',
  Integration.Settings in 'src\config\Integration.Settings.pas';

begin
  ReportMemoryLeaksOnShutdown := True;

  try
    TIntegrationSettings.Load;
    TIntegrationManager.RunDemo;
    Readln;
  except
    on E: Exception do
    begin
      Writeln(E.ClassName, ': ', E.Message);
      Readln;
    end;
  end;
end.

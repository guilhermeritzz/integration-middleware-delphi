# Integration Middleware (Delphi)

Aplicação console em Delphi que demonstra um **middleware de integração** com fila thread-safe, workers concorrentes, política de retry, métricas e cliente mock configurável.

O objetivo é simular o processamento de itens de integração (por exemplo, envio de pedidos a um endpoint externo), com falhas controladas e reprocessamento automático.

## Como funciona

```mermaid
flowchart LR
  Manager[TIntegrationManager] -->|enfileira itens| Queue[TIntegrationQueue]
  Queue --> W1[Worker 1]
  Queue --> W2[Worker 2]
  Queue --> Wn[Worker N]
  W1 --> Mock[TMockIntegrationClient]
  W2 --> Mock
  Wn --> Mock
  Mock -->|sucesso| Metrics[TIntegrationMetrics]
  Mock -->|falha + retry| Queue
  Mock -->|falha definitiva| Metrics
```

1. O `TIntegrationManager` carrega a configuração e enfileira `TotalItems` itens.
2. Vários `TIntegrationWorker` (threads) consomem a fila de forma concorrente.
3. Cada worker envia o item via `TMockIntegrationClient` (simula latência e taxa de sucesso).
4. Em caso de falha, a `TIntegrationRetryPolicy` decide se o item volta para a fila ou é marcado como falha definitiva.
5. Ao final, o console exibe totais de sucesso, falha, retries e tempo decorrido.

## Estrutura do projeto

```
integration-middleware-delphi/
├── MiddlewareDemo.dpr          # Ponto de entrada (console)
├── MiddlewareDemo.dproj        # Projeto Delphi
└── src/
    ├── config/
    │   └── Integration.Settings.pas   # Leitura/validação do middleware.ini
    ├── core/
    │   ├── Integration.Types.pas      # Tipos e status do item
    │   ├── Integration.Queue.pas      # Fila thread-safe
    │   ├── Integration.Worker.pas     # Workers (TThread)
    │   ├── Integration.Manager.pas    # Orquestração da demo
    │   └── Integration.RetryPolicy.pas
    └── services/
        ├── Integration.Logger.pas     # Log thread-safe no console
        ├── Integration.Metrics.pas    # Contadores thread-safe
        └── Integration.MockClient.pas # Cliente simulado
```

## Requisitos

- Delphi / RAD Studio com suporte a `System.Generics.Collections`, `System.SyncObjs` e `System.IniFiles`
- Windows (usa `Winapi.Windows` nos workers e no mock client)
- Plataforma alvo: **Win32** (saída padrão em `src\app\Win32\Debug` ou `Release`)

## Como executar

1. Abra `MiddlewareDemo.dproj` no Delphi.
2. Compile e execute (`F9` ou *Run*).
3. O executável procura `middleware.ini` no mesmo diretório do `.exe`.
   - Se o arquivo não existir, ele é criado automaticamente com valores padrão.
4. Ao terminar o processamento, o resumo é impresso no console. Pressione **Enter** para encerrar.

Saída típica do executável:

- `src\app\Win32\Debug\MiddlewareDemo.exe`
- `src\app\Win32\Release\MiddlewareDemo.exe`

## Configuração (`middleware.ini`)

Arquivo gerado ao lado do executável. Exemplo:

```ini
[Middleware]
WorkerCount=3
TotalItems=10
MaxRetries=3
QueuePollIntervalMs=200

[MockClient]
Endpoint=/mock/integrations
RequestDelayMs=500
SuccessRate=70

[Logging]
Enabled=True
LogToConsole=True
```

| Seção / chave | Descrição | Padrão |
| --- | --- | --- |
| `Middleware.WorkerCount` | Quantidade de threads consumidoras | `3` |
| `Middleware.TotalItems` | Itens enfileirados no início | `10` |
| `Middleware.MaxRetries` | Tentativas máximas por item (além da primeira) | `3` |
| `Middleware.QueuePollIntervalMs` | Intervalo de espera quando a fila está vazia (ms) | `200` |
| `MockClient.Endpoint` | Endpoint simulado associado a cada item | `/mock/integrations` |
| `MockClient.RequestDelayMs` | Latência simulada de cada envio (ms) | `500` |
| `MockClient.SuccessRate` | Probabilidade de sucesso (0–100) | `70` |
| `Logging.Enabled` | Liga/desliga o logger | `True` |
| `Logging.LogToConsole` | Escreve logs no console | `True` |

Valores inválidos são normalizados na carga (por exemplo, `WorkerCount < 1` vira `1`, `SuccessRate` é limitado a `0..100`).

## Componentes principais

| Unidade | Responsabilidade |
| --- | --- |
| `Integration.Types` | `TIntegrationItem` e status (`Pending`, `Processing`, `Success`, `Failed`) |
| `Integration.Queue` | Fila FIFO protegida por `TCriticalSection` |
| `Integration.Worker` | Consome a fila, processa itens e aplica retry |
| `Integration.RetryPolicy` | Decide se o item pode ser reenfileirado |
| `Integration.MockClient` | Simula chamada externa com delay e taxa de sucesso |
| `Integration.Metrics` | Contadores thread-safe (total, sucesso, falha, retries, ativos) |
| `Integration.Logger` | Log `[INFO]` / `[ERROR]` com timestamp |
| `Integration.Settings` | Carrega, valida e persiste defaults do INI |
| `Integration.Manager` | Monta o cenário, inicia workers e imprime o resumo |

## Fluxo de um item

1. Status inicial: `isPending`
2. Worker faz dequeue → `isProcessing`
3. `TMockIntegrationClient.Send`:
   - **Sucesso** → `isSuccess` e métrica de sucesso
   - **Falha** e ainda há tentativas → incrementa `AttemptCount`, reenfileira (`isPending`) e conta retry
   - **Falha** sem tentativas restantes → `isFailed` e métrica de falha
4. O processamento termina quando `sucesso + falha >= TotalItems`

## Experimentos úteis

Altere o `middleware.ini` e rode de novo para observar o comportamento:

- `SuccessRate=100` — todos os itens devem suceder sem retries
- `SuccessRate=0` e `MaxRetries=0` — todos falham na primeira tentativa
- `WorkerCount=1` vs `WorkerCount=8` — impacto da concorrência no tempo total
- `RequestDelayMs=0` — reduz a latência simulada e acelera a demo

## Observações

- Este projeto é uma **demo educacional/arquitetural**, não um middleware de produção.
- O cliente de integração é **mock**: não há HTTP real nem persistência de fila.
- Detecção de memory leaks está habilitada no shutdown (`ReportMemoryLeaksOnShutdown := True`).

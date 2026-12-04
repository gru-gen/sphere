# src

| Folder | Content | Rule |
|---|---|---|
| `Services/<Name>/` | one microservice per folder: `Sphere.<Name>.Api` and, where Clean Architecture is used, `Domain`, `Application`, `Infrastructure` | a service never references another service's project |
| `BuildingBlocks/` | shared infrastructure code: `Core`, `Data`, `Runtime`, `Web`, `Messaging` | no domain types; CA2007 is on here |
| `Contracts/` | `.proto` files for gRPC, JSON schemas and sample messages for events | the only thing services share; every change is checked for compatibility in CI |
| `Gateway/` | YARP gateway and BFF | |
| `Web/` | Blazor storefront | stays on the renderer's synchronization context (`Web/.editorconfig`) |
| `AppHost/`, `ServiceDefaults/` | Aspire orchestration and the service chassis | |

# Reporting

The windows service to store events and process them through a pipeline to transform and populate reporting data in a SQL DataStore.

## Requirements

- [dotnet-core 2.2](https://dotnet.microsoft.com/download/thank-you/dotnet-sdk-2.2.401-windows-x64-installer)
- dotnet standard 2.0
- [Erlang](https://www.erlang.org/downloads)
- [RabbitMQ](https://www.rabbitmq.com/download.html)

### Installation

Configuring `RabbitMQ` is done via the `rabbitmq.ps1` script.

To initialize the `RabbitMQ` service and create an *admin* user load the script and execute

```
ps Initialize
```

To get credentials after initialization is complete load the script and execute

```
ps Get-Credentials
```
### Usage

Running `SkyWire.Reporting.Messaging.WindowsService` in *DEBUG* will execute locally and process messages in `Rabbit MQ`.

### Contributing

Pull request are required and must follow SkyWire's [Coding Guidelines](https://skywireinc.atlassian.net/wiki/spaces/DEV/pages/759791686/Coding+Guidelines).

Integration tests are required for any `Predeploy` or `Postdeploy` changes.

For more information see [here](https://skywireinc.atlassian.net/wiki/spaces/DEV/pages/663846916/Guidelines).
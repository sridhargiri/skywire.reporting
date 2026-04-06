FROM microsoft/nanoserver@sha256:8f78a4a7da4464973a5cd239732626141aec97e69ba3e4023357628630bc1ee2
ARG CONFIGURATION
WORKDIR /bin
COPY bin/${CONFIGURATION}/SkyWire.Reporting.Database.dacpac ./
CMD ["powershell", "Copy-Item", "*.*", "-Destination", "../Reporting"]
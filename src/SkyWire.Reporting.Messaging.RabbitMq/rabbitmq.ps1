$manufacturerPath = "$env:PROGRAMDATA\SkyWire"
$installPath = "$manufacturerPath\Reporting"
$filePath ="$installPath\rabbitmq.json"

function Get-Credentials {
	# Read in credentials
	$credentials = Get-Content -Raw -Path $filePath | ConvertFrom-Json
	$key = $env:SKYWIRE_REPORTING_KEY
	$password = Decrypt-String $key $credentials.Password

	# Create user object
	$user = New-Object -TypeName psobject
	$user | Add-Member -MemberType NoteProperty -Name Username -Value $credentials.username
	$user | Add-Member -MemberType NoteProperty -Name Password -Value $password 
	$user | ConvertTo-Json
}

function Initialize {
	# If directory doesn't exist create it
	If(!(Test-Path $manufacturerPath)) {
		New-Item -Path $manufacturerPath -ItemType "directory"
	}

	If(!(Test-Path $installPath)) {
		New-Item -Path $installPath -ItemType "directory"
	}

	# If xml doesn't exist create it
	If(!(Test-Path $filePath)) { 
		# Create username and password
		$key = "$($env:SKYWIRE_REPORTING_KEY)"
		$id = [guid]::newguid().ToString()
		$password = Encrypt-String $key $id
		$user = New-Object -TypeName psobject
		$user | Add-Member -MemberType NoteProperty -Name Username -Value "admin" 
		$user | Add-Member -MemberType NoteProperty -Name Password -Value $password
		$user | ConvertTo-Json | Out-File $filePath
	}

	$programFilesPath = "$($env:ProgramW6432)"
	If (!($programFilesPath)) {
		$programFilesPath = "$($env:PROGRAMFILES)"
	}

	# Get path to Rabbitmq installation
	$rabbitmqCliPath = Resolve-Path -Path "$programFilesPath\RabbitMQ Server\rabbitmq_server-*\sbin"

	# Read in credentials
	$credentials = Get-Content -Raw -Path $filePath | ConvertFrom-Json
	$key = "$($env:SKYWIRE_REPORTING_KEY)"
	$username = $credentials.username
	$password = Decrypt-String $key $credentials.Password

	# Navigate to CLI path
	cd $rabbitmqCliPath

	# Enable plugins
	.\rabbitmq-plugins.bat enable rabbitmq_management
	.\rabbitmq-plugins.bat enable rabbitmq_shovel rabbitmq_shovel_management

	# Create admin
	.\rabbitmqctl.bat delete_user admin
	.\rabbitmqctl.bat add_user $username $password
	.\rabbitmqctl.bat set_user_tags $username administrator
	.\rabbitmqctl.bat set_permissions -p / $username ".*" ".*" ".*"

	# Delete guest
	.\rabbitmqctl.bat delete_user guest
}

function Create-AesManagedObject($key, $IV) {
    $aesManaged = New-Object "System.Security.Cryptography.AesManaged"
    $aesManaged.Mode = [System.Security.Cryptography.CipherMode]::CBC
    $aesManaged.Padding = [System.Security.Cryptography.PaddingMode]::Zeros
    $aesManaged.BlockSize = 128
    $aesManaged.KeySize = 256
    if ($IV) {
        if ($IV.getType().Name -eq "String") {
            $aesManaged.IV = [System.Convert]::FromBase64String($IV)
        }
        else {
            $aesManaged.IV = $IV
        }
    }
    if ($key) {
        if ($key.getType().Name -eq "String") {
            $aesManaged.Key = [System.Convert]::FromBase64String($key)
        }
        else {
            $aesManaged.Key = $key
        }
    }
    $aesManaged
}

function Encrypt-String($key, $unencryptedString) {
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($unencryptedString)
    $aesManaged = Create-AesManagedObject $key
    $encryptor = $aesManaged.CreateEncryptor()
    $encryptedData = $encryptor.TransformFinalBlock($bytes, 0, $bytes.Length);
    [byte[]] $fullData = $aesManaged.IV + $encryptedData
    $aesManaged.Dispose()
    [System.Convert]::ToBase64String($fullData)
}

function Decrypt-String($key, $encryptedStringWithIV) {
    $bytes = [System.Convert]::FromBase64String($encryptedStringWithIV)
    $IV = $bytes[0..15]
    $aesManaged = Create-AesManagedObject $key $IV
    $decryptor = $aesManaged.CreateDecryptor();
    $unencryptedData = $decryptor.TransformFinalBlock($bytes, 16, $bytes.Length - 16);
    $aesManaged.Dispose()
    [System.Text.Encoding]::UTF8.GetString($unencryptedData).Trim([char]0)
}


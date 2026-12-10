@description('Region wdrożenia Azure.')
param location string = 'germanywestcentral'

@description('Nazwa użytkownika administratora Linux.')
param adminUsername string = 'azureuser'

@description('Publiczny klucz SSH w formacie OpenSSH. Klucz prywatny zostaje na Twoim komputerze.')
param sshPublicKey string

@description('Twój publiczny adres IPv4 z maską /32, np. 203.0.113.10/32. Dostęp SSH jest ograniczony do tego adresu.')
param sshSourceAddressPrefix string

@description('SKU użyte przez działającą VM. Dostępność przydziału zależy od regionu i pojemności Azure.')
param vmSize string = 'Standard_D2ls_v7'

@description('Prefiks adresów VNet. Podaj wartość z konfiguracji sieci albo wolny zakres dla nowego wdrożenia.')
param vnetAddressPrefix string

@description('Prefiks podsieci. Podaj wartość z konfiguracji sieci albo wolny zakres dla nowego wdrożenia.')
param subnetAddressPrefix string

var vmName = 'vm-lab1-cloud'
var vnetName = 'vnet-germanywestcentral-1'
var subnetName = 'snet-germanywestcentral-1'
var cloudInitWithApp = replace(loadTextContent('./cloud-init.yaml'), '__APP_PY_BASE64__', base64(loadTextContent('./app.py')))
var cloudInit = replace(cloudInitWithApp, '__SCHEMA_SQL_BASE64__', base64(loadTextContent('./schema.sql')))

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'nsg-lab1-cloud'
  location: location
  properties: {
    securityRules: [
      {
        name: 'Allow-HTTP'
        properties: {
          priority: 1000
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '80'
        }
      }
      {
        name: 'Allow-SSH-My-IP'
        properties: {
          priority: 1010
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: sshSourceAddressPrefix
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '22'
        }
      }
    ]
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [ vnetAddressPrefix ]
    }
    subnets: [
      {
        name: subnetName
        properties: {
          addressPrefix: subnetAddressPrefix
        }
      }
    ]
  }
}

resource publicIp 'Microsoft.Network/publicIPAddresses@2024-05-01' = {
  name: 'vm-lab1-cloud-ip'
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
    publicIPAddressVersion: 'IPv4'
  }
}

resource nic 'Microsoft.Network/networkInterfaces@2024-05-01' = {
  name: 'nic-lab1-cloud'
  location: location
  properties: {
    networkSecurityGroup: {
      id: nsg.id
    }
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: publicIp.id
          }
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', vnet.name, subnetName)
          }
        }
      }
    ]
  }
}

resource vm 'Microsoft.Compute/virtualMachines@2024-03-01' = {
  name: vmName
  location: location
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    priority: 'Spot'
    evictionPolicy: 'Deallocate'
    osProfile: {
      computerName: vmName
      adminUsername: adminUsername
      customData: base64(cloudInit)
      linuxConfiguration: {
        disablePasswordAuthentication: true
        ssh: {
          publicKeys: [
            {
              path: '/home/${adminUsername}/.ssh/authorized_keys'
              keyData: sshPublicKey
            }
          ]
        }
      }
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: 'ubuntu-24_04-lts'
        sku: 'server'
        version: 'latest'
      }
      osDisk: {
        name: 'osdisk-lab1-cloud'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        diskSizeGB: 30
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic.id
          properties: {
            primary: true
          }
        }
      ]
    }
  }
}

output vmName string = vm.name
output publicIpAddress string = publicIp.properties.ipAddress
output region string = location
output size string = vmSize

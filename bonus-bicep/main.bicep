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

@description('Adresacja nowej, odizolowanej sieci VNet.')
param vnetAddressPrefix string = '10.30.0.0/16'

@description('Adresacja podsieci w nowej sieci.')
param subnetAddressPrefix string = '10.30.1.0/24'

var vmName = 'vm-lab1-bicep'
var vnetName = 'vnet-lab1-bicep'
var subnetName = 'snet-lab1-bicep'
var resourceTags = { project: 'chmura-lab1', student: 'igor', task: 'bicep-bonus' }
var cloudInitWithApp = replace(loadTextContent('./cloud-init.yaml'), '__APP_PY_BASE64__', base64(loadTextContent('./app.py')))
var cloudInit = replace(cloudInitWithApp, '__SCHEMA_SQL_BASE64__', base64(loadTextContent('./schema.sql')))

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'nsg-lab1-bicep'
  tags: resourceTags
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
  tags: resourceTags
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
  name: 'pip-lab1-bicep'
  location: location
  tags: resourceTags
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
    publicIPAddressVersion: 'IPv4'
  }
}

resource nic 'Microsoft.Network/networkInterfaces@2024-05-01' = {
  name: 'nic-lab1-bicep'
  location: location
  tags: resourceTags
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
  tags: resourceTags
  properties: {
    hardwareProfile: {
      vmSize: vmSize
      vmSizeProperties: {
        vCPUsAvailable: 1
      }
    }
    priority: 'Spot'
    evictionPolicy: 'Deallocate'
    billingProfile: {
      maxPrice: -1
    }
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
        name: 'osdisk-lab1-bicep'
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
output configuredVcpus int = 1

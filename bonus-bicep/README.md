# Bonus: wdrożenie VM przez Bicep

Szablon tworzy osobny zestaw zasobów w regionie `germanywestcentral`, niezależnie od działającego wdrożenia w `rg-lab1-cloud`.

- VM: `vm-lab1-bicep`, Ubuntu 24.04, Standard_D2ls_v7, Spot, eviction `Deallocate`.
- Konfiguracja CPU: 1 dostępny vCPU z SKU D2ls_v7 (portal pokazał 1 z 2 dla działającej maszyny).
- Dysk systemowy: 30 GiB Standard HDD LRS.
- Sieć: nowa VNet `10.30.0.0/16` i podsieć `10.30.1.0/24`; brak peeringu z istniejącą siecią.
- HTTP/80 publiczny, SSH/22 tylko z adresu autora.
- Instalacja Nginx, PostgreSQL, Flask/Gunicorn oraz aplikacji odbywa się przez custom data/cloud-init.
- Zasoby otrzymują tagi `project`, `student`, `task`.

Koszt Spot z wcześniej widocznej stawki wynosi około 0,0249 USD/h za compute; przy dłuższym działaniu doliczą się dysk, IP i inne użycie. Po udokumentowaniu udanego wdrożenia zatrzymaj/dealokuj tę testową VM. Nie wdrażaj tego szablonu do grupy `rg-lab1-cloud`.

Użyj `az bicep build`, następnie `az deployment group validate`, `what-if` i dopiero `az deployment group create`. Jeśli `cloud-init` zgłosi błąd, sam sukces wdrożenia VM nie dowodzi jeszcze automatycznej instalacji aplikacji.

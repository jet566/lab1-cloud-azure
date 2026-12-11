# Bonus: wdrożenie VM przez Bicep

Szablon tworzy osobny zestaw zasobów w regionie `swedencentral`, niezależnie od działającego wdrożenia w `rg-lab1-cloud`.

- VM: `vm-lab1-bicep`, Ubuntu 24.04, Standard_D2ls_v7, Spot, eviction `Deallocate`.
- Konfiguracja CPU: domyślne 2 vCPU; próba wymuszenia 1 vCPU została odrzucona przez Azure dla tego SKU w Sweden Central.
- Dysk systemowy: 30 GiB Standard HDD LRS.
- Sieć: nowa VNet `10.30.0.0/16` i podsieć `10.30.1.0/24`; brak peeringu z istniejącą siecią.
- HTTP/80 publiczny, SSH/22 tylko z adresu autora.
- Instalacja Nginx, PostgreSQL, Flask/Gunicorn oraz aplikacji odbywa się przez custom data/cloud-init.
- Zasoby otrzymują tagi `project`, `student`, `task`.

Wcześniejsza stawka 0,0249 USD/h dotyczyła Germany West Central; ceny dla Sweden Central nie potwierdzono. Przy dłuższym działaniu dochodzi koszt VM, dysku, IP i innych zasobów. Wdrożenie `lab1-bicep-bonus` zakończyło się `Succeeded`; VM `vm-lab1-bicep` uruchomiła cloud-init, a Nginx, PostgreSQL i `lab1-app.service` były aktywne. Nginx początkowo serwował stronę domyślną; usunięto link do `sites-enabled/default` i sprawdzono `/health` z wynikiem HTTP 200 oraz stronę z trzema wierszami. Po udokumentowaniu udanego wdrożenia zatrzymaj/dealokuj tę testową VM. Nie wdrażaj tego szablonu do grupy `rg-lab1-cloud`.

Przebieg i potwierdzone wyniki zapisano w `Wdrozenie_Bicep.md`. Użyj `az bicep build`, następnie `az deployment group validate`, `what-if` i dopiero `az deployment group create`. Sam sukces wdrożenia nie dowodzi działania aplikacji; sprawdź status cloud-init, usługi i HTTP.

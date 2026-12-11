# Lab 1 — modele usług chmurowych i maszyny wirtualne

Laboratorium porównuje wdrożenie aplikacji Flask w modelach IaaS i PaaS na Microsoft Azure. Dokumenty do oddania znajdują się w `Do_oddania/`.

## Zawartość

- `implementacja/app.py`, `schema.sql` — aplikacja Flask i schemat PostgreSQL dla VM.
- `implementacja/cloud-init.yaml` — szablon konfiguracji VM; Bicep wstawia do niego kod aplikacji i SQL w Base64.
- `implementacja/main.bicep` — Bicep dla nowego wdrożenia z potwierdzonymi ustawieniami VM: Germany West Central, Standard_D2ls_v7, Spot/Deallocate, użytkownik `azureuser`, dysk Standard HDD LRS 30 GiB oraz nazwy VM/VNet/podsieci/publicznego IP. Prefiksy VNet i podsieci są wymaganymi parametrami, bo dokładne CIDR nie zachowały się w zrzutach. Szablon nie jest eksportem istniejącego stanu i należy go wdrażać do nowej grupy zasobów, nie nadpisywać działającej VM.
- `implementacja/paas/` — wariant Flask z SQLite i archiwum wdrożeniowe.
- `bonus-bicep/` — osobny Bicep do bonusowego wdrożenia VM; wdrożenie `lab1-bicep-bonus` w `rg-lab1-bicep` zakończyło się powodzeniem w Sweden Central.
- `Do_oddania/Sprawozdanie_Lab1.docx` — raport z wynikami i zrzutami.
- `Do_oddania/Prezentacja_Lab1.pptx` — prezentacja do części teoretycznej.

## Wdrożone warianty

**IaaS:** Ubuntu Server 24.04 LTS, Standard_D2ls_v7 (2 vCPU/4 GiB), Azure Spot, Nginx, Gunicorn/Flask i PostgreSQL 16. HTTP jest dostępne przez port 80; SSH ograniczono do adresu autora. Baza działa lokalnie na VM. Przydział mniejszego SKU nie był dostępny w subskrypcji/regionie. VM jest w Germany West Central.

**PaaS:** Azure App Service Linux F1 w Sweden Central, Flask i SQLite dołączona do paczki. Plan F1 w pierwszym regionie był zablokowany limitem regionalnym.

Bicep konfiguruje Spot z polityką Deallocate i pozostawia domyślną maksymalną cenę Spot Azure. Nie odtwarza ograniczenia do 1 z 2 vCPU z portalu. Cloud-init jest szablonem startowym; końcowa VM wymagała napraw przez Run Command z powodu błędu cloud-init. Wartości sekretów i prywatny klucz SSH nie należą do repozytorium. Do uruchomienia aplikacji IaaS wymagane są zmienne `DB_NAME`, `DB_USER`, `DB_PASSWORD` (oraz opcjonalnie `DB_HOST`). Pakiet PaaS uruchamia aplikację z bazą `lab1.db`.

## Koszty i ograniczenia

W portalu podczas tworzenia Spot VM pokazano 0,0249 USD/h. Przy założeniu 730 h daje to około 18,18 USD/mies. za samo compute; dysk, adres IP, migawka i transfer są poza tym szacunkiem. Ograniczenie konfiguracji do 1 z 2 vCPU nie zmniejsza bazowej ceny VM. App Service F1 jest warstwą Free i ma ograniczenia zasobów. Budżet Azure skonfigurowano na 100 USD miesięcznie z progami 50%, 80% i 100%.

Bonus Bicep: VM Spot `vm-lab1-bicep` (`Standard_D2ls_v7`) utworzona w Sweden Central z nową siecią i tagami; zapis w `bonus-bicep/Wdrozenie_Bicep.md`. Cloud-init zainstalował oprogramowanie i uruchomił usługi; po starcie ręcznie wyłączono domyślną stronę Nginx, po czym `/health` zwrócił HTTP 200. Jedna próba w Germany West Central została odrzucona przez limit Spot; wymuszenie 1 vCPU odrzucono dla tego SKU w Sweden Central.

Zasoby Azure pozostawiono do czasu oddania i oceny laboratorium. Po ocenie należy usunąć grupę `rg-lab1-cloud` i sprawdzić, czy App Service oraz plan w Sweden Central znajdują się w tej grupie, czy poza nią.

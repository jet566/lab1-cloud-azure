# Zapis wdrożenia bonusowego przez Bicep

- Grupa zasobów: `rg-lab1-bicep`.
- Region zasobów: `swedencentral` (region dozwolony dla subskrypcji; Germany West Central odrzucono przy walidacji przez limit LowPriorityCores).
- Wdrożenie: `lab1-bicep-bonus`, wynik `Succeeded`.
- VM: `vm-lab1-bicep`, Ubuntu 24.04, `Standard_D2ls_v7`, Spot, polityka Deallocate, 2 domyślne vCPU.
- Sieć: VNet `10.30.0.0/16`, podsieć `10.30.1.0/24`; HTTP/80 otwarty, SSH/22 ograniczony do źródłowego IP.
- Zasoby oznaczono tagami `project=chmura-lab1`, `student=igor`, `task=bicep-bonus`.
- Walidacja ARM: `Succeeded`; podgląd zmian wskazał utworzenie zasobów.
- `cloud-init status --long`: `done`, bez błędów; `nginx`, `postgresql`, `lab1-app.service` aktywne.
- Po starcie Nginx nadal wyświetlał stronę domyślną; usunięto link `sites-enabled/default` i zrestartowano usługę. Test `/health` zwrócił HTTP 200, a strona wyświetliła trzy rekordy z PostgreSQL. Szablon cloud-init poprawiono tak, by po zmianie konfiguracji jawnie restartował Nginx przy kolejnych wdrożeniach.

## Ograniczenia napotkane

- Germany West Central: walidacja odrzucona, bo limit Spot wynosił 3 rdzenie, 2 były już wykorzystane, a nowa VM wymagała 2.
- Sweden Central: Azure odrzuciło wymuszenie `vCPUsAvailable: 1` dla `Standard_D2ls_v7`; wdrożenie powiodło się po pozostawieniu domyślnych 2 vCPU.
- Stawka 0,0249 USD/h pochodzi z ekranu tworzenia wcześniejszej VM w Germany West Central i nie jest potwierdzoną stawką dla Sweden Central.

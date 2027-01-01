<p align="right">🇵🇱 <strong>Polski</strong> &nbsp;|&nbsp; <a href="ROADMAP_EN.md">🇬🇧 English</a></p>

# Roadmapa rozwoju — Ada Makefile Utils Framework (AMU Builder)

<p align="center">
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-3.9.2-brightgreen.svg?style=for-the-badge" alt="Version 3.9.2"></a>
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a><br>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> Dokument zawiera wyłącznie **otwarte kierunki rozwoju** po wydaniu `v3.9.2`.
> Zrealizowane kamienie milowe (`v1.0.0` – `v3.9.2`) znajdują się w katalogu [`CHANGELOG/`](CHANGELOG/).

---

## 🧭 Pozostałe ścieżki badawczo-rozwojowe

* **Ścieżka A (Pełne wsparcie Windows — WIP):** PowerShell / MSYS2, `.exe`, `sha256sum`, flagi linkera i CI na `windows-latest` *(docelowo testowane na runnerze GitHub Actions `windows-latest`)*.
* **Ścieżka B (Migracja AUnit 28+):** po ustabilizowaniu nowego API `AUnit.Test_Info` (`Package_Name`, `Location`, `Suffix`) w indeksie Alire — aktualizacja szablonów `tests/` oraz zdjęcie ograniczenia `/=27.0.0 & <28.0.0`.
* **Ścieżka C (`amu-spark-summary.py`):** poprawka parsera `gnatprove.out`, który przy niektórych wersjach `gnatprove` wypisuje `0 | 0 | 0 | 0` mimo realnych dowiedzionych sprawdzeń (wyłapane na `chron-ada`: 42 checks proved).
* **Ścieżka D (`make alr-tree`):** nowy cel w `04-utils.mk` oparty na `alr show --tree` do czytelnego podglądu drzewa zależności, pinów i środowiska Alire.
* **Ścieżka E (Tryb zwięzły pod agentów AI — `QUIET=1`):** opcjonalny tryb wyjścia dla wszystkich poleceń AMU Engine (odfiltrowanie szumu `Compile [Ada] ...`, wypisywanie wyłącznie błędów/ostrzeżeń oraz opcjonalny zapis krótkiego `errors_only.txt`).

---

## ⚖️ Zasady kwalifikacji nowych funkcji

1. **Zero narzutu na czas codziennego budowania** — narzędzia nie spowalniają `make build` / `make test`.
2. **Przenośność** — priorytet macOS i Linux, docelowo Windows.
3. **Pełna parzystość PL / EN** — weryfikowana przez `make check-parity`.
4. **Zasada *fail-safe*** — brak narzędzia opcjonalnego nie blokuje kompilacji ani testów.

---

## 📄 Licencja i autor

| Atrybut | Szczegóły |
| :--- | :--- |
| **Projekt** | **Ada Makefile Utils Framework (AMU Builder)** · `v3.9.2` |
| **Autor** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **Licencja** | [Apache License 2.0](LICENSE) · [Tłumaczenie PL](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **Wsparcie OS** | macOS (Apple Silicon / Intel) · Linux *(Windows: WIP)* |

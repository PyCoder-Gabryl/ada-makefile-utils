<p align="right">🇵🇱 <strong>Polski</strong> &nbsp;|&nbsp; <a href="ROADMAP_EN.md">🇬🇧 English</a></p>

# Roadmapa rozwoju — Ada Makefile Utils Framework (AMU Builder)

<p align="center">
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-3.0.0-brightgreen.svg?style=for-the-badge" alt="Version 3.0.0"></a>
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a><br>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> Dokument zawiera wyłącznie **planowane prace i otwarte kierunki rozwoju** po wydaniu `v3.0.0`.
> Historia zrealizowanych kamieni milowych (`v1.0.0` – `v3.0.0`) znajduje się w katalogu [`CHANGELOG/`](CHANGELOG/).

---

## 🚀 Kolejne wydania `v3.x` — Rozszerzenie profili IDE

* Rozbudowa modułu `amu-ide.py` i `ide/profiles/` o kolejne edytory:
  * **Helix** (`.helix/languages.toml` + `ada_language_server`)
  * **Kate** (`.kateproject` + gotowa konfiguracja LSP w `post-install.txt`)
  * **Sublime Text** (`*.sublime-project` + `LSP`)
  * **Vim / Neovim**, **Emacs** (`.dir-locals.el`) oraz **Pulsar**

---

## 🧭 Ścieżki badawczo-rozwojowe (Eksploracja)

* **Ścieżka A (`sanitized`):** czwarty profil kompilacji GPRbuild z `AddressSanitizer` / `UBSan`.
* **Ścieżka B (Podtypy Programu i archetypy):** wybór przy inicjalizacji między **Terminal CLI**, **Terminal TUI ANSI**, **GUI** oraz **Czysta domena SPARK**.
* **Ścieżka C (`make doc`):** automatyczna dokumentacja API ze specyfikacji `.ads` do HTML/Markdown.
* **Ścieżka D (`make bench`):** mikrobenchmarki oparte o `Ada.Real_Time`.
* **Ścieżka E (`make alr-check`):** walidacja skrzynki przed publikacją w Alire (`alr publish --dry-run`).
* **Ścieżka F (Pełne wsparcie Windows — WIP):** PowerShell / MSYS2, `.exe`, `sha256sum`, flagi linkera i CI na `windows-latest` *(obecnie priorytetem są macOS i Linux)*.
* **Ścieżka G (Biblioteka + wbudowane `example/` z `SCOPE=example`):** wspólne repozytorium dla pakietu Ada i aplikacji konsumenta w `example/` obsługiwane jednym parametrem `make`.

---

## 🏁 Etap audytu historycznego `teneb-makefile`

* Porównanie obecnych modułów AMU Engine z historycznym systemem `make/` i `make-tools/` z projektu Teneb w celu upewnienia się, że żadna użyteczna funkcja nie została pominięta ani przekłamana.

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
| **Projekt** | **Ada Makefile Utils Framework (AMU Builder)** · `v3.0.0` |
| **Autor** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **Licencja** | [Apache License 2.0](LICENSE) · [Tłumaczenie PL (informacyjne)](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **Wsparcie OS** | macOS (Apple Silicon / Intel) · Linux *(Windows: w fazie rozwojowej / WIP)* |

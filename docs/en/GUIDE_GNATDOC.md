# Guide: API Documentation with `gnatdoc`, `.ads` Comments, and Sections

## 1. Usage
```bash
make doc              # generates HTML into doc/api/index.html (+ Ada highlight)
make example-doc      # for library example/ subproject
```
If `gnatdoc` is missing, install it globally (into `~/.alire/bin`, without touching `alire.toml`):
```bash
alr install gnatdoc_bin
```

## 2. `*.gpr` Configuration (`package Documentation`)
- **`project.gpr.tpl` / `library.gpr.tpl`:** active `Excluded_Project_Files` (defaults to
  `config/<project>_config.gpr`; add local `vendor/` `.gpr` files here), `Output_Dir ("html")`
  (`doc/api`), and `Resources_Dir ("html")` (`doc/gnatdoc_html` — light/dark theme).
  Optional (commented out): `Documentation_Pattern` and `Image_Dirs`.
- **`example-app/example.gpr.tpl`:** active `Excluded_Project_Files` and `Output_Dir ("html")`.
- **`make doc`:** auto-populates missing `doc/gnatdoc_html` and runs the `ada-doc-highlight.py`
  post-processor (UTF-8 meta, Ada syntax highlighting preserving HTML links, description box,
  and hiding section banner frames).

## 3. Standard for `.ads` Comments and Section Layout
1. **Trailing comments (always below declarations):** `gnatdoc4` binds the comment block
   immediately **following** a declaration (`package`, `type`, `procedure`, `function`, constant,
   exception) — with no blank line between the declaration and `--  Description`.
2. **Package description:** place directly below `package Name is` (separated by a blank line
   from the closing line of the AMU file header).
3. **Section banners in `.ads` (`--  ====...` / `--  ----...`):** split large specs logically
   (e.g. `PUBLIC TYPES & CONSTANTS`, `PUBLIC OPERATIONS`, `PRIVATE PART`). **Always leave a blank
   line above and below a section banner** so `gnatdoc` does not attach it to declarations;
   section banners are hidden automatically in HTML output.
4. **Internal comments in `.ads`:** separate with a blank line from declarations or use `--  @exclude`.
5. **Encoding:** UTF-8 (`-gnatW8`) is enabled across AMU project templates.

## 4. Tags in `.ads` Comments
| Tag | Purpose | Example |
| :--- | :--- | :--- |
| `@description` | Detailed description of a package / type / subprogram | `--  @description Full behavior.` |
| `@summary` | Short summary | `--  @summary Adds two numbers.` |
| `@param` | Subprogram parameter description | `--  @param A First operand.` |
| `@return` | Function return value description | `--  @return Sum of A and B.` |
| `@exception` | Exception raised by a subprogram | `--  @exception IO_Error Write failure.` |
| `@field` | Record component description | `--  @field Host Server hostname.` |
| `@value` | Enumeration literal description | `--  @value Info Informational message.` |
| `@formal` | Generic formal parameter description | `--  @formal Element_Type Element type.` |
| `@no_subprograms` | Hides subprogram list in package summary | `--  @no_subprograms` |
| `@exclude` | Hides an entity from API docs | `--  @exclude Internal helper.` |

## 5. Reference `.ads` Layout
```ada
--  (80-col AMU file header followed by a blank line)

package Sample is
   --  Main package description placed directly under package ... is.

   --  =========================================================================
   --  PUBLIC TYPES & CONSTANTS
   --  =========================================================================

   type Log_Level is (Info, Warn, Error);
   --  Log severity levels.
   --  @value Info Informational message.
   --  @value Warn Recoverable warning.
   --  @value Error Recoverable error.

   --  =========================================================================
   --  PUBLIC OPERATIONS
   --  =========================================================================

   function Add_Safe (A, B : Natural) return Natural
     with Pre => A <= 100_000 and then B <= 100_000;
   --  Adds two bounded natural numbers.
   --  @param A First operand.
   --  @param B Second operand.
   --  @return Sum of A + B.
end Sample;
```

## 6. Useful Links
- GNATdoc User Guide: https://docs.adacore.com/live/wave/gnatdoc4/html/gnatdoc-doc/index.html
- `.gpr` Configuration: https://docs.adacore.com/live/wave/gnatdoc4/html/gnatdoc-doc/configuration.html
- GitHub Repository: https://github.com/AdaCore/gnatdoc

## 7. Quick AI Prompt (annotating `.ads` files)
```text
Add gnatdoc4 comments to the provided .ads files:
- always place comments IMMEDIATELY below declarations (trailing comments "--  Description", no blank line);
- place the package description directly under "package ... is";
- keep section banner frames ("--  ===="), separated by a blank line above and below each frame;
- include concise descriptions and @param, @return, @exception, @field, @value, @formal tags;
- keep SPARK contracts and code intact, maintain 3-space indent and 120-column limit;
- leave .adb files untouched.
```

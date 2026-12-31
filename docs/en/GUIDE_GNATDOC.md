# Guide: API Documentation with `gnatdoc` and `make doc`

## 1. Usage

```bash
make doc              # generates HTML into doc/api/index.html
make example-doc      # for library example/ subproject
```
If `gnatdoc` is missing, install it globally (into `~/.alire/bin`, without modifying your project's `alire.toml`):
```bash
alr install gnatdoc_bin
```

## 2. `*.gpr` Configuration (`package Documentation`)

AMU templates (`project.gpr.tpl`, `library.gpr.tpl`) include:
* `Excluded_Project_Files` — skips local subproject `.gpr` files (relative to root dir),
* `Output_Dir ("html")` — outputs to `doc/api`,
* optional (commented): `Documentation_Pattern`, `Resources_Dir`, `Image_Dirs`.

## 3. Tags in `.ads` Comments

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

## 4. `.ads` Example

```ada
package Sample is

   type Log_Level is (Info, Warn, Error);
   --  Log severity levels.
   --  @value Info Informational message.
   --  @value Warn Recoverable warning.
   --  @value Error Recoverable error.

   function Add_Safe (A, B : Natural) return Natural
     with Pre => A <= 100_000 and then B <= 100_000;
   --  Adds two bounded natural numbers.
   --  @param A First operand.
   --  @param B Second operand.
   --  @return Sum of A + B.

end Sample;
```

## 5. Useful Links
* GNATdoc User Guide: https://docs.adacore.com/live/wave/gnatdoc4/html/gnatdoc-doc/index.html
* `.gpr` Configuration: https://docs.adacore.com/live/wave/gnatdoc4/html/gnatdoc-doc/configuration.html
* GitHub Repository: https://github.com/AdaCore/gnatdoc

## 6. Quick AI Prompt (annotating `.ads` files)

```text
Add gnatdoc comments to the provided .ads files:
- include concise descriptions and @param, @return, @exception, @field, @value, @formal tags;
- always place comments AFTER declarations (trailing comments, e.g. "--  Description");
- keep SPARK contracts and code intact, maintain 3-space indent and 120-column limit;
- leave .adb files untouched.
```

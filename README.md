# jing.nvim

Neovim plugin for validating XML files against RELAX NG schemas using [jing](https://relaxng.org/jclark/jing.html).

## Why?

Lemminx (the standard XML LSP) doesn't support:
- RELAX NG Compact (RNC) schemas
- Root element-based schema detection (like emacs nxml-mode)

This plugin uses jing to provide validation for workflows that rely on `schemas.xml` locating rules.

## Requirements

- Neovim 0.10+
- jing: `brew install jing-trang`

## Installation

```lua
{
  "benomahony/jing.nvim",
  ft = "xml",
}
```

## Features

- Auto-validates on save
- Parses `schemas.xml` in project root
- Supports both `<documentElement>` and `<uri>` rules
- Shows diagnostics in standard LSP diagnostic UI
- Works with RELAX NG Compact (`.rnc`) schemas

## Commands

- `:JingValidate` - validate current buffer
- `:JingToggle` - enable/disable validation

## schemas.xml Format

```xml
<?xml version="1.0"?>
<locatingRules xmlns="http://thaiopensource.com/ns/locating-rules/1.0">
  <uri resource="talks.xml" uri="lib/schemas/talks.rnc"/>
  <documentElement localName="paper" uri="lib/schemas/paper.rnc"/>
</locatingRules>
```

## License

MIT

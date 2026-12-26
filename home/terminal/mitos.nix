{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    foldl'
    mkEnableOption
    mkIf
    mkOption
    optionalAttrs
    optionals
    recursiveUpdate
    types
    ;

  cfg = config.terminal.mitos;

  tomlFormat = pkgs.formats.toml { };

  mkLanguageOption =
    description: mkEnableOption "${description} language support in Mitos";

  biomeServer = {
    biome = {
      command = "biome";
      args = [ "lsp-proxy" ];
    };
  };

  typescriptServer = {
    typescript-language-server.config.tsserver = {
      path = "${pkgs.typescript}/lib/node_modules/typescript/lib/tsserver.js";
    };
  };

  texlabServer = {
    texlab = {
      config = {
        latex = {
          build = {
            onSave = true;
            executable = "latexmk";
            args = [
              "-lualatex"
              "-shell-escape"
              "-interaction=nonstopmode"
              "-synctex=1"
              "%f"
            ];
          };
        };
      };
    };
  };

  rustAnalyzerServer = {
    rust-analyzer.config.check = {
      command = "clippy";
    };
  };

  myTheme = {
    inherits = "base16_default_dark";
    palette = {
      base00 = "#1d1f21";
      base01 = "#282a2e";
      base02 = "#373b41";
      base03 = "#6c6c6c";
      base04 = "#b4b7b4";
      base05 = "#c5c8c6";
      base06 = "#e0e0e0";
      base07 = "#ffffff";
      base08 = "#3971ed";
      base09 = "#fba922";
      base0A = "#fba922";
      base0B = "#fba922";
      base0C = "#3971ed";
      base0D = "#3971ed";
      base0E = "#a36ac7";
      base0F = "#cc342b";
    };
    "ui.background" = { };
    "ui.statusline.normal" = {
      fg = "base0E";
      bg = "base01";
      modifiers = [ "bold" ];
    };
    "ui.statusline.insert" = {
      fg = "base08";
      bg = "base01";
      modifiers = [ "bold" ];
    };
    "ui.statusline.select" = {
      fg = "base09";
      bg = "base01";
      modifiers = [ "bold" ];
    };
    "ui.linenr.selected" = {
      fg = "base0E";
      bg = "base01";
      modifiers = [ "bold" ];
    };
  };

  editorConfig = {
    theme = "my_theme";
    editor = {
      color-modes = true;
      cursorline = true;
      bufferline = "multiple";

      soft-wrap.enable = true;

      auto-save = {
        focus-lost = true;
        after-delay.enable = true;
      };

      cursor.shape = {
        insert = "bar";
        normal = "block";
        select = "underline";
      };

      file-picker = {
        hidden = false;
        ignore = false;
      };

      indent-guides = {
        character = "┊";
        render = true;
        skip-levels = 1;
      };

      end-of-line-diagnostics = "hint";
      inline-diagnostics.cursor-line = "warning";

      lsp = {
        display-inlay-hints = true;
        display-messages = true;
      };

      statusline = {
        left = [
          "mode"
          "file-name"
          "spinner"
          "read-only-indicator"
          "file-modification-indicator"
        ];
        right = [
          "diagnostics"
          "selections"
          "register"
          "file-type"
          "file-line-ending"
          "position"
        ];
        mode = {
          normal = "󰆾";
          insert = "󰏫";
          select = "󰒉";
        };
      };
    };
  };

  languageServers = foldl' recursiveUpdate { } (
    optionals cfg.languages.css [ biomeServer ]
    ++ optionals cfg.languages.javascript [
      biomeServer
      typescriptServer
    ]
    ++ optionals cfg.languages.json [ biomeServer ]
    ++ optionals cfg.languages.latex [ texlabServer ]
    ++ optionals cfg.languages.rust [ rustAnalyzerServer ]
    ++ optionals cfg.languages.typescript [
      biomeServer
      typescriptServer
    ]
  );

  languagesList =
    optionals cfg.languages.bash [
      {
        name = "bash";
        language-servers = [ "bash-language-server" ];
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.c [
      {
        name = "c";
        language-servers = [ "clangd" ];
      }
      {
        name = "cpp";
        language-servers = [ "clangd" ];
      }
    ]
    ++ optionals cfg.languages.css [
      {
        name = "css";
        language-servers = [
          "vscode-css-language-server"
          "tailwindcss-ls"
          "biome"
        ];
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.html [
      {
        name = "html";
        language-servers = [
          "vscode-html-language-server"
          "tailwindcss-ls"
        ];
        formatter = {
          command = "prettier";
          args = [
            "--stdin-filepath"
            "%{buffer_name}"
          ];
        };
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.javascript [
      {
        name = "javascript";
        language-servers = [
          {
            name = "typescript-language-server";
            except-features = [ "format" ];
          }
          "biome"
        ];
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.json [
      {
        name = "json";
        language-servers = [
          {
            name = "vscode-json-language-server";
            except-features = [ "format" ];
          }
          "biome"
        ];
        formatter = {
          command = "biome";
          args = [
            "format"
            "--indent-style"
            "space"
            "--stdin-file-path"
            "%{buffer_name}"
          ];
        };
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.julia [
      {
        name = "julia";
        language-servers = [ "julia" ];
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.latex [
      {
        name = "latex";
        language-servers = [ "texlab" ];
      }
    ]
    ++ optionals cfg.languages.markdown [
      {
        name = "markdown";
        language-servers = [ "marksman" ];
        formatter = {
          command = "hongdown";
          args = [
            "--line-width=120"
            "--stdin"
          ];
        };
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.nix [
      {
        name = "nix";
        formatter = {
          command = "nixpkgs-fmt";
        };
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.python [
      {
        name = "python";
        language-servers = [ "ruff" ];
        formatter = {
          command = "ruff";
          args = [
            "format"
            "-"
          ];
        };
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.rust [
      {
        name = "rust";
        language-servers = [ "rust-analyzer" ];
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.terraform [
      {
        name = "terraform";
        language-servers = [ "terraform-ls" ];
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.toml [
      {
        name = "toml";
        language-servers = [ "taplo" ];
        formatter = {
          command = "taplo";
          args = [
            "fmt"
            "-o"
            "column_width=120"
            "-"
          ];
        };
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.typescript [
      {
        name = "typescript";
        language-servers = [
          {
            name = "typescript-language-server";
            except-features = [ "format" ];
          }
          "biome"
        ];
        formatter = {
          command = "biome";
          args = [
            "format"
            "--indent-style"
            "space"
            "--stdin-file-path"
            "%{buffer_name}"
          ];
        };
        auto-format = true;
      }
    ]
    ++ optionals cfg.languages.yaml [
      {
        name = "yaml";
        language-servers = [ "yaml-language-server" ];
        formatter = {
          command = "prettier";
          args = [
            "--stdin-filepath"
            "%{buffer_name}"
          ];
        };
        auto-format = true;
      }
    ];

  languagesConfig =
    optionalAttrs (languageServers != { }) {
      language-server = languageServers;
    }
    // optionalAttrs (languagesList != [ ]) {
      language = languagesList;
    };

  languagePackages =
    optionals cfg.languages.bash [ pkgs.bash-language-server ]
    ++ optionals cfg.languages.c [ pkgs.clang-tools ]
    ++ optionals cfg.languages.css (
      with pkgs;
      [
        vscode-langservers-extracted
        tailwindcss-language-server
        biome
      ]
    )
    ++ optionals cfg.languages.html (
      with pkgs;
      [
        vscode-langservers-extracted
        tailwindcss-language-server
        prettier
      ]
    )
    ++ optionals cfg.languages.javascript (
      with pkgs;
      [
        typescript-language-server
        typescript
        biome
      ]
    )
    ++ optionals cfg.languages.json (
      with pkgs;
      [
        vscode-langservers-extracted
        biome
      ]
    )
    ++ optionals cfg.languages.julia [
      (pkgs.julia-bin.withPackages [ "LanguageServer" ])
    ]
    ++ optionals cfg.languages.latex [ pkgs.texlab ]
    ++ optionals cfg.languages.markdown (
      with pkgs;
      [
        marksman
        hongdown
      ]
    )
    ++ optionals cfg.languages.nix (
      with pkgs;
      [
        nil
        nixd
        nixpkgs-fmt
      ]
    )
    ++ optionals cfg.languages.python [ pkgs.ruff ]
    ++ optionals cfg.languages.rust [ pkgs.rust-analyzer ]
    ++ optionals cfg.languages.terraform [ pkgs.terraform-ls ]
    ++ optionals cfg.languages.toml [ pkgs.taplo ]
    ++ optionals cfg.languages.typescript (
      with pkgs;
      [
        typescript-language-server
        typescript
        biome
      ]
    )
    ++ optionals cfg.languages.yaml (
      with pkgs;
      [
        yaml-language-server
        prettier
      ]
    );
in
{
  options.terminal.mitos = {
    enable = mkEnableOption "Mitos editor configuration";

    defaultEditor = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to set Mitos as the default editor.";
    };

    languages = {
      bash = mkLanguageOption "Bash";
      c = mkLanguageOption "C/C++ (clangd)";
      css = mkLanguageOption "CSS";
      html = mkLanguageOption "HTML";
      javascript = mkLanguageOption "JavaScript";
      json = mkLanguageOption "JSON";
      julia = mkLanguageOption "Julia";
      latex = mkLanguageOption "LaTeX (texlab)";
      markdown = mkLanguageOption "Markdown";
      nix = mkLanguageOption "Nix";
      python = mkLanguageOption "Python (ruff)";
      rust = mkLanguageOption "Rust (rust-analyzer)";
      terraform = mkLanguageOption "Terraform";
      toml = mkLanguageOption "TOML";
      typescript = mkLanguageOption "TypeScript";
      yaml = mkLanguageOption "YAML";
    };
  };

  config = mkIf cfg.enable {
    home.packages = [
      inputs.mitos.packages.${pkgs.stdenv.hostPlatform.system}.default
    ]
    ++ languagePackages;

    home.sessionVariables = mkIf cfg.defaultEditor {
      EDITOR = "ms";
    };

    xdg.configFile = {
      "mitos/config.toml".source = tomlFormat.generate "mitos-config.toml" editorConfig;
      "mitos/themes/my_theme.toml".source = tomlFormat.generate "mitos-my-theme.toml" myTheme;
    }
    // optionalAttrs (languagesConfig != { }) {
      "mitos/languages.toml".source = tomlFormat.generate "mitos-languages.toml" languagesConfig;
    };
  };
}

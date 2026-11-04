{ config, pkgs, ... }:
{
  programs.nixvim = {
    plugins.lsp =
      let
        fallbackLsp = {
          enable = true;
          packageFallback = true;
        };
        # Gate startup on framework-specific evidence; package.json/.git alone
        # would start both servers in unrelated web projects.
        frameworkRoot = configNames: dependencies: {
          __raw = ''
            function(bufnr, on_dir)
              local config_names = vim.json.decode([=[${builtins.toJSON configNames}]=])
              local dependencies = vim.json.decode([=[${builtins.toJSON dependencies}]=])
              local filename = vim.api.nvim_buf_get_name(bufnr)
              if filename == "" then return end
              local dir = vim.fs.dirname(filename)
              while dir do
                for _, name in ipairs(config_names) do
                  if vim.uv.fs_stat(vim.fs.joinpath(dir, name)) then
                    on_dir(dir)
                    return
                  end
                end
                local package_path = vim.fs.joinpath(dir, "package.json")
                if vim.fn.filereadable(package_path) == 1 then
                  local ok, package = pcall(function()
                    return vim.json.decode(table.concat(vim.fn.readfile(package_path), "\n"))
                  end)
                  if ok and type(package) == "table" then
                    for _, section in ipairs({ "dependencies", "devDependencies", "peerDependencies" }) do
                      local declared = package[section]
                      if type(declared) == "table" then
                        for _, dependency in ipairs(dependencies) do
                          if declared[dependency] then
                            on_dir(dir)
                            return
                          end
                        end
                      end
                    end
                  end
                end
                if vim.uv.fs_stat(vim.fs.joinpath(dir, ".git")) then return end
                local parent = vim.fs.dirname(dir)
                if parent == dir then return end
                dir = parent
              end
            end
          '';
        };
        configFiles =
          names:
          builtins.concatMap (
            name:
            map (extension: "${name}.${extension}") [
              "js"
              "ts"
              "mjs"
              "mts"
              "cjs"
              "cts"
            ]
          ) names;
      in
      {
        enable = true;
        capabilities = ''
          capabilities = require("cmp_nvim_lsp").default_capabilities(capabilities)
        '';
        servers = {
          nixd = fallbackLsp // {
            settings =
              let
                # Use the editable checkout, rather than a copy in /nix/store.
                flake = ''(builtins.getFlake "${config.home.homeDirectory}/nix-config")'';
              in
              {
                nixpkgs.expr = "import ${flake}.inputs.nixpkgs { }";
                options = {
                  nixos.expr = ''${flake}.nixosConfigurations."amd-laptop".options'';
                  home_manager.expr = ''${flake}.homeConfigurations."generic-linux".options'';
                };
              };
          };
          buf_ls = fallbackLsp;
          clangd = fallbackLsp // {
            cmd = [
              "clangd"
              "--background-index"
              "--clang-tidy"
              "--completion-style=detailed"
              "--header-insertion=iwyu"
              "--function-arg-placeholders"
              "--fallback-style=llvm"
            ];
            filetypes = [
              "c"
              "cpp"
              "objc"
              "objcpp"
              "cuda"
            ];
            rootMarkers = [
              ".clangd"
              ".clang-tidy"
              ".clang-format"
              "compile_commands.json"
              "compile_flags.txt"
              "configure.ac"
              ".git"
            ];
          };
          gopls = fallbackLsp;

          rust_analyzer = fallbackLsp // {
            installCargo = false;
            installRustc = false;
            installRustfmt = false;
          };
          vtsls = fallbackLsp // {
            settings.vtsls.autoUseWorkspaceTsdk = true;
          };
          eslint = fallbackLsp;
          vue_ls = fallbackLsp // {
            package = pkgs.vue-language-server;
            vtslsIntegration = true;
          };
          html = fallbackLsp;
          cssls = fallbackLsp;
          tailwindcss = fallbackLsp // {
            extraOptions = {
              workspace_required = true;
              root_dir = frameworkRoot (configFiles [ "tailwind.config" ]) [ "tailwindcss" ];
            };
          };
          unocss = fallbackLsp // {
            package = pkgs.callPackage ./packages/unocss-language-server { };
            cmd = [
              "unocss-language-server"
              "--stdio"
            ];
            extraOptions = {
              workspace_required = true;
              root_dir =
                frameworkRoot
                  (configFiles [
                    "uno.config"
                    "unocss.config"
                  ])
                  [
                    "unocss"
                    "@unocss/nuxt"
                    "@unocss/vite"
                    "@unocss/postcss"
                    "@unocss/webpack"
                    "@unocss/astro"
                  ];
            };
          };
          jsonls = fallbackLsp // {
            settings = {
              json = {
                validate.enable = true;
              };
            };
          };
          pyright = fallbackLsp;
          tinymist = fallbackLsp;
        };
      };

    extraPlugins = with pkgs.vimPlugins; [
      hover-nvim
    ];

    extraConfigLua =
      builtins.readFile ./lua/lsp-diagnostics.lua + "\n" + builtins.readFile ./lua/hover.lua;

    keymaps = [
      {
        mode = "n";
        key = "gd";
        action = "<cmd>lua vim.lsp.buf.definition()<CR>";
        options.desc = "Go to definition";
      }
      {
        mode = "n";
        key = "gD";
        action = "<cmd>lua vim.lsp.buf.declaration()<CR>";
        options.desc = "Go to declaration";
      }
      {
        mode = "n";
        key = "gr";
        action = "<cmd>lua vim.lsp.buf.references()<CR>";
        options.desc = "References";
      }
      {
        mode = "n";
        key = "gi";
        action = "<cmd>lua vim.lsp.buf.implementation()<CR>";
        options.desc = "Implementation";
      }
      {
        mode = "n";
        key = "K";
        action.__raw = ''
          function()
            local bufnr = vim.api.nvim_get_current_buf()
            local hover_win = vim.b[bufnr].hover_preview

            if hover_win and vim.api.nvim_win_is_valid(hover_win) then
              require("hover").enter()
              return
            end

            require("hover").open()
          end
        '';
        options.desc = "Diagnostics and LSP hover";
      }
      {
        mode = "n";
        key = "<leader>ca";
        action = "<cmd>lua vim.lsp.buf.code_action()<CR>";
        options.desc = "Code action";
      }
      {
        mode = "n";
        key = "<leader>cr";
        action = "<cmd>lua vim.lsp.buf.rename()<CR>";
        options.desc = "Rename symbol";
      }
    ];
  };
}

{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
{
  dotenv.disableHint = true;

  # https://devenv.sh/basics/
  enterShell = ''
    export ANSIBLE_COLLECTIONS_PATH="$PWD/.ansible/collections:$ANSIBLE_COLLECTIONS_PATH";
    export ANSIBLE_ROLES_PATH="$PWD/.ansible/roles:$ANSIBLE_ROLES_PATH";
    export PATH="$PWD/scripts:$PATH";

    mkdir -p .ansible/collections .ansible/roles

    if [ -f requirements.yml ]; then
        reqs_hash_file=.ansible/requirements.yml.sha256
        if ! sha256sum -c - < $reqs_hash_file 2> /dev/null; then
            echo "requirements.yml changed, installing ansible-galaxy dependencies..."
            ansible-galaxy collection install -r requirements.yml
            ansible-galaxy role install -r requirements.yml
            sha256sum requirements.yml > "$reqs_hash_file"
        fi
    fi

  '';

  env.GREET = "devenv";
  env.UV_PYTHON_DOWNLOADS = "never";
  env.ANSIBLE_CONFIG = "ansible.cfg";

  # https://devenv.sh/packages/
  packages = with pkgs; [
    bash-completion
    git
    vim
    stgit
    uv
    ansible-lint
    yamllint
    ruff
    shellcheck
  ];

  # https://devenv.sh/languages/
  # languages.rust.enable = true;
  languages.python = {
    enable = true;
    venv.enable = true;
    uv = {
      enable = true;
      sync.enable = true;
    };
  };

  scripts.play = {
    description = "Run ansible playbook";
    exec = ''
      ansible-playbook --diff -v "$@" 2>&1 | tee ansible.log
    '';
  };

  # https://github.com/cachix/git-hooks.nix
  git-hooks = {
    enable = true;

    hooks = {
      ansible-lint = {
        enable = true;
        pass_filenames = true;
      };
      check-added-large-files.enable = true;
      end-of-file-fixer.enable = true;
      nixfmt.enable = true;
      ruff.enable = true;
      ruff-format.enable = true;
      shellcheck.enable = true;
      trim-trailing-whitespace.enable = true;
    };
  };
  # See full reference at https://devenv.sh/reference/options/
}

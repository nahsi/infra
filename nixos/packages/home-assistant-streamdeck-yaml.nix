{ pkgs, ... }:
let
  python = pkgs.python313;
in
python.pkgs.buildPythonApplication rec {
  pname = "home-assistant-streamdeck-yaml";
  version = "2026.5.2";
  pyproject = true;

  src = pkgs.fetchFromGitHub {
    owner = "basnijholt";
    repo = "home-assistant-streamdeck-yaml";
    tag = "v${version}";
    hash = "sha256-PEzKkTF009lQUVK0B7nsc5o5sIYC+Kn7B8mWF9T3AFo=";
  };

  # opacity: MDI icons are hardcoded to 30% brightness, https://github.com/basnijholt/home-assistant-streamdeck-yaml/issues/155
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail '"unidep[toml]"' "" \
      --replace-fail 'dynamic = ["version", "dependencies"]' 'dynamic = ["version"]'
    substituteInPlace home_assistant_streamdeck_yaml.py \
      --replace-fail 'import asyncio' $'import asyncio\nimport os' \
      --replace-fail 'ASSETS_PATH = SCRIPT_DIR / "assets"' \
        'ASSETS_PATH = Path(os.environ.get("STREAMDECK_ASSETS", SCRIPT_DIR / "assets"))' \
      --replace-fail 'opacity=0.3,' 'opacity=1.0,'
  '';

  env.SETUPTOOLS_SCM_PRETEND_VERSION = version;

  build-system = with python.pkgs; [
    setuptools
    setuptools-scm
  ];

  dependencies = with python.pkgs; [
    cairosvg
    jinja2
    lxml
    pillow
    pydantic_1
    python-dotenv
    pyyaml
    requests
    rich
    streamdeck
    websockets
  ];

  postInstall = ''
    mkdir -p $out/share/${pname}
    cp -r assets $out/share/${pname}/
  '';

  pythonImportsCheck = [ "home_assistant_streamdeck_yaml" ];

  meta.mainProgram = pname;
}

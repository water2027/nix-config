{
  lib,
  buildNpmPackage,
  importNpmLock,
  makeWrapper,
  nodejs,
}:
buildNpmPackage {
  pname = "unocss-language-server";
  version = "0.1.9";
  src = ./.;

  npmDeps = importNpmLock { npmRoot = ./.; };
  npmConfigHook = importNpmLock.npmConfigHook;
  dontNpmBuild = true;
  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/unocss-language-server
    cp -r node_modules $out/lib/unocss-language-server/
    makeWrapper ${lib.getExe nodejs} $out/bin/unocss-language-server \
      --add-flags "$out/lib/unocss-language-server/node_modules/unocss-language-server/bin/index.js"
    runHook postInstall
  '';

  meta = {
    description = "UnoCSS language server";
    homepage = "https://github.com/xna00/unocss-language-server";
    license = lib.licenses.mit;
    mainProgram = "unocss-language-server";
    platforms = nodejs.meta.platforms;
  };
}

#!/bin/sh
# Monta os pacotes que as pessoas baixam. Roda num Linux x86-64 com gcc, na raiz do repositório:
#   sh pacote/montar.sh PASTA_DO_MOTOR PASTA_DE_SAIDA
# PASTA_DO_MOTOR tem uma pasta por versão do StarveJIT, com libstarvejit_dst.so, libstarvejit.so e LICENSE.
set -eu
motor=$1 saida=$2
versao=$(sed -n 's/^version = "\(.*\)"/\1/p' modinfo.lua)
p=dst-server-turbo-linux
t=$(mktemp -d)
mkdir -p "$t/$p/lib" "$t/$p/engine" "$saida"
gcc -O2 -fPIC -shared -Wall -Wextra -o "$t/$p/lib/nativo.so" servidor/nativo.c -ldl -lpthread
nova=$(objdump -T "$t/$p/lib/nativo.so" | grep -o 'GLIBC_[0-9.]*' | sort -Vu | tail -1)
[ "$(printf '%s\nGLIBC_2.29\n' "$nova" | sort -V | tail -1)" = GLIBC_2.29 ] || { echo "a parte nativa pede $nova: não roda em sistemas mais antigos"; exit 1; }
strip "$t/$p/lib/nativo.so"
for m in "$motor"/*/; do
  v=$(basename "$m")
  mkdir "$t/$p/engine/$v"
  cp "$m/libstarvejit_dst.so" "$m/libstarvejit.so" "$m/LICENSE" "$t/$p/engine/$v/"
done
cp pacote/linux/install.sh pacote/linux/start.sh pacote/linux/turbo pacote/linux/turbo.conf LICENSE "$t/$p/"
cp pacote/linux/README.md "$t/$p/README.md"
echo "$versao" > "$t/$p/VERSION"
chmod 755 "$t/$p/install.sh" "$t/$p/start.sh" "$t/$p/turbo"
# Sem datas nem donos: o mesmo código dá sempre o mesmo arquivo, e dá para conferir o que foi publicado.
tar --sort=name --owner=0 --group=0 --numeric-owner --mtime='UTC 2026-01-01' --mode='u+rw,go=rX' -cf - -C "$t" "$p" | gzip -9n > "$saida/$p-x64.tar.gz"
rm -r -- "${t:?}"
( cd "$saida" && sha256sum *.tar.gz | tee SHA256SUMS.txt )

#!/bin/sh
# Monta os pacotes que as pessoas baixam. Roda num Linux x86-64 com gcc e python3, na raiz do repositório:
#   sh pacote/montar.sh PASTA_DE_SAIDA
# O motor não vai junto: os instaladores baixam o StarveJIT oficial da página do autor.
# Sem datas nem donos: o mesmo código dá sempre os mesmos arquivos, e dá para conferir o que foi publicado.
set -eu
saida=$1
versao=$(sed -n 's/^## //p' oficina/novidades.md | head -1)  # a dos pacotes, que pode sair sem versão nova do mod
t=$(mktemp -d)
mkdir -p "$saida"

p=dst-server-turbo-linux
mkdir -p "$t/$p/lib"
gcc -O2 -fPIC -shared -Wall -Wextra -o "$t/$p/lib/nativo.so" servidor/nativo.c -ldl -lpthread
nova=$(objdump -T "$t/$p/lib/nativo.so" | grep -o 'GLIBC_[0-9.]*' | sort -Vu | tail -1)
[ "$(printf '%s\nGLIBC_2.29\n' "$nova" | sort -V | tail -1)" = GLIBC_2.29 ] || { echo "a parte nativa pede $nova: não roda em sistemas mais antigos"; exit 1; }
strip "$t/$p/lib/nativo.so"
cp pacote/linux/install.sh pacote/linux/start.sh pacote/linux/turbo pacote/linux/turbo.conf pacote/linux/README.md LICENSE "$t/$p/"
echo "$versao" > "$t/$p/VERSION"
chmod 755 "$t/$p/install.sh" "$t/$p/start.sh" "$t/$p/turbo"
tar --sort=name --owner=0 --group=0 --numeric-owner --mtime='UTC 2026-01-01' --mode='u+rw,go=rX' -cf - -C "$t" "$p" | gzip -9n > "$saida/$p-x64.tar.gz"

python3 pacote/windows/empacotar.py "$saida/dst-server-turbo-windows-x64.zip"

rm -r -- "${t:?}"
( cd "$saida" && sha256sum *.tar.gz *.zip | tee SHA256SUMS.txt )

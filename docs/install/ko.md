# 추가 최적화 활성화 방법

[English](en.md) · [Português](pt.md) · [Español](es.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Polski](pl.md) · [Русский](ru.md) · **한국어** · [简体中文](zh.md) · [繁體中文](zht.md)

[서버 최적화](https://steamcommunity.com/sharedfiles/filedetails/?id=3866275545) 모드는 그 자체로 이미 서버를 가볍게 합니다. 이 페이지의 최적화는 모드가 설치할 수 없는 별도의 프로그램에 들어 있습니다.

**서버나 세계를 여는 사람만 설치하면 됩니다.** 접속만 하는 플레이어는 아무것도 할 필요가 없습니다.

| 활성화되는 기능 | 달라지는 점 | Windows | Linux |
| --- | --- | --- | --- |
| **엔진 가속** | 게임의 계산이 빨라져 많은 생물, 모드, 큰 전투의 부담이 줄어듭니다. | 예 | 예 |
| **멈춤 없는 저장** | 게임을 멈추지 않고 세계를 저장합니다. | 아니요 | 예 |
| **큰 메모리 페이지** | 프로세서가 메모리에 쓰는 시간이 줄어듭니다. | 아니요 | 예 |

엔진은 f1sherb0y가 만든 공식 [StarveJIT](https://github.com/f1sherb0y/StarveJIT)이며 MIT 라이선스입니다. 설치 프로그램은 제작자의 페이지에서 엔진을 내려받고, 제작자에게 오류 보고서를 보내는 프로그램은 설치하지 않습니다. 아무것도 전송되지 않습니다.

> 무료 오픈 소스 프로그램이며 Klei Entertainment와 관련이 없고 **보증이 없습니다**. 사용에 따른 책임은 본인에게 있습니다. 시작하기 전에 세계 폴더를 복사해 두세요.

<a name="windows"></a>
## Windows

1. 게임과 이 PC에서 실행 중인 서버를 모두 닫으세요.
2. [dst-server-turbo-windows-x64.zip](https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-windows-x64.zip)을 내려받아 원하는 폴더에 압축을 푸세요.
3. `install_windows.bat`을 더블 클릭하세요. 게임 폴더는 자동으로 찾습니다. 전용 서버라면 서버 폴더를 이 파일 위로 끌어다 놓으세요.
4. 게임을 열고 자신의 세계에 들어가세요. 패널의 **서버** 페이지에 **엔진 가속: 켜짐**이 표시되어야 합니다.

제거하려면 모두 닫고 `uninstall_windows.bat`을 더블 클릭하세요.

- `dbghelp.dll` 파일에는 디지털 서명이 없어서 Windows나 백신이 경고할 수 있습니다. 반드시 이 페이지의 링크에서만 내려받으세요.
- FPS 제한 해제 프로그램처럼 게임의 `bin64` 폴더에 `.dll` 파일을 넣는 다른 프로그램을 사용하면, 충돌을 피하기 위해 엔진은 스크립트 부분만 켭니다. 여전히 도움이 되지만 효과는 줄어듭니다.

<a name="linux"></a>
## Linux

Ubuntu 20.04, Debian 11 이상(glibc 2.29 이상)의 64비트 전용 서버용입니다. root 권한이 필요 없고 게임 폴더를 건드리지 않습니다.

1. 서버 터미널에서, 게임을 실행하는 사용자로 입력하세요.

   ```sh
   curl -LO https://github.com/C0ffiz/dst-server-turbo/releases/latest/download/dst-server-turbo-linux-x64.tar.gz
   tar -xzf dst-server-turbo-linux-x64.tar.gz
   sh dst-server-turbo-linux/install.sh
   ```

2. 설치가 끝날 때 표시되는 명령으로 세계를 시작하세요. Ctrl+C를 누르면 저장하고 모두 닫습니다.

   ```sh
   ~/.local/share/dst-server-turbo/start.sh Cluster_1
   ```

3. 서버를 시작하는 스크립트가 이미 있다면 그 안의 명령 앞에 `turbo`를 붙이세요.

   ```sh
   ~/.local/share/dst-server-turbo/turbo ./dontstarve_dedicated_server_nullrenderer_x64 -cluster Cluster_1 -shard Master
   ```

4. 게임에 접속하세요. 패널의 **서버** 페이지에 세 가지 최적화가 **켜짐**으로 표시되어야 합니다.

- 일부만 끄려면 `~/.local/share/dst-server-turbo/turbo.conf`에서 1을 0으로 바꾸고 서버를 다시 시작하세요.
- 제거: `sh dst-server-turbo-linux/install.sh --uninstall`. 그다음 원래 명령을 사용하세요.
- 임대 서버: 업체가 서버 시작 명령을 바꿀 수 있게 해 줄 때만 사용할 수 있습니다. 이 페이지를 고객 지원에 보여 주세요.

## 게임이 업데이트되면

엔진은 알고 있는 게임 버전에서만 켜집니다. 게임이 업데이트되면 제작자가 새 버전을 낼 때까지 엔진은 스스로 꺼져 있고 게임은 평소처럼 실행됩니다. 며칠 걸릴 수 있습니다. 새 버전이 나오면 설치 프로그램을 다시 실행하세요. 항상 최신 버전을 내려받습니다. 지원하는 버전은 [제작자의 페이지](https://github.com/f1sherb0y/StarveJIT/releases)에 있습니다.

## 문제가 생기면

- **계속 "비활성"으로 표시됨:** 게임이 최근에 업데이트되었을 수 있습니다. 설치 프로그램을 다시 실행하고, 그래도 그대로면 며칠 뒤에 다시 해 보세요. 나머지는 계속 작동합니다.
- **서버가 시작되지 않거나 종료됨:** 제거한 뒤 해결되는지 확인하세요. 그다음 게임 버전과 화면에 나온 내용을 적어 [알려 주세요](https://github.com/C0ffiz/dst-server-turbo/issues).

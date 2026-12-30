/*
 * Parte nativa do otimizador do servidor dedicado de Don't Starve Together (Linux x86-64). Não altera código nem
 * memória do jogo e não depende da versão. Faz duas coisas:
 *
 * 1. Mede. O laço principal dorme com nanosleep() quando termina um ciclo. O tempo entre acordar e voltar a dormir é
 *    o trabalho do ciclo. Só com OTIMIZADOR_SAIDA=/pasta/Master:
 *      /pasta/Master.jsonl    uma linha a cada 10 s
 *      /pasta/Master.travas   uma linha por travamento (ciclo mais longo que OTIMIZADOR_TRAVA_MS, padrão 500)
 *
 * 2. Copia o processo para salvar em segundo plano, só com OTIMIZADOR_SALVAR=1. O mod conversa com este módulo
 *    abrindo arquivos de nome especial, "otm.<pedido>", que não existem no disco: a leitura devolve a resposta.
 *      existe                 "sim" se o salvamento em segundo plano está ligado
 *      paginas                "sim" se as páginas grandes estão ligadas
 *      medida                 com a medição ligada: relógio (us), trabalho (us) desde o início, pior ciclo (us) desde a
 *                             última pergunta e memória (MB)
 *      salvar.copiar          "filho" na cópia; "pai <us>" no jogo; "ocupado", "sem_memoria" ou "erro"
 *      salvar.fim.ok          na cópia, depois de conferir: avisa o jogo e encerra
 *      salvar.fim.erro        na cópia: avisa que falhou e encerra
 *      salvar.ver             no jogo: "rodando", "ok <bytes> <resumo> <ms>", "erro" ou "nenhum"
 *      salvar.esperar         no jogo: igual, mas espera a cópia terminar
 *      salvar.conferir.<bytes> na cópia: "ok" se o arquivo do mundo está completo no disco
 *      salvar.resumo          resumo do último arquivo de mundo gravado por este processo
 *
 * 3. Remonta as páginas grandes de memória, só com OTIMIZADOR_PAGINAS=1. Elas deixam o jogo uns 13% mais leve, e cada
 *    cópia do processo as divide. Depois de cada salvamento o vigia pede ao Linux para juntá-las de novo, aos poucos.
 *
 * gcc -O2 -fPIC -shared -Wall -Wextra -o nativo.so nativo.c -ldl -lpthread
 */
#define _GNU_SOURCE
#include <features.h>
/* Compilado num Linux novo, tem de rodar nos mais velhos: a glibc 2.38 troca strtol e sscanf por versões que só ela tem, e a
 * 2.34 mudou estas funções de lugar. As versões antigas continuam em todas. Conferir com: objdump -T nativo.so | grep GLIBC_2 */
#undef __GLIBC_USE_C2X_STRTOL
#define __GLIBC_USE_C2X_STRTOL 0
#undef __GLIBC_USE_C23_STRTOL
#define __GLIBC_USE_C23_STRTOL 0
__asm__(".symver dlsym,dlsym@GLIBC_2.2.5");
__asm__(".symver pthread_create,pthread_create@GLIBC_2.2.5");
__asm__(".symver pthread_sigmask,pthread_sigmask@GLIBC_2.2.5");
__asm__(".symver pthread_attr_setstacksize,pthread_attr_setstacksize@GLIBC_2.2.5");
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <link.h>
#include <poll.h>
#include <pthread.h>
#include <signal.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/prctl.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

extern int __xstat(int, const char *, struct stat *); /* o stat() com nome próprio só existe da glibc 2.33 em diante */

#define FAIXAS 2001            /* 0,5 ms cada, até 1 s; a última guarda o resto */
#define JANELA_NS 10000000000LL
#define LIMITE_ARQUIVO (4L << 20)
#ifndef PRIMEIRA_NS
#define PRIMEIRA_NS 60000000000LL /* o mundo já carregou: monta as páginas grandes pela primeira vez */
#endif
#ifndef VIGIA_NS
#define VIGIA_NS 100000000L    /* de quanto em quanto tempo o vigia olha; a bancada usa 2 ms */
#endif

typedef struct {
    atomic_uint faixa[FAIXAS];
    atomic_llong soma, maior, dormido, atraso;
    atomic_uint ciclos, acima33, acima100;
} janela_t;

static int (*real_nanosleep)(const struct timespec *, struct timespec *);
static int (*real_usleep)(useconds_t);
static janela_t janelas[2];
static atomic_int ativa;           /* índice da janela que o jogo está preenchendo */
static atomic_llong acordou;       /* quando o ciclo atual começou; 0 = dormindo ou ainda não começou */
static char saida[480];
static long long trava_ns = 500000000LL, inicio_ns;
static int ligado, medir, paginas;
static atomic_llong remontar_em;   /* quando juntar as páginas grandes de novo; 0 = nada a fazer */
static __thread int principal = -1;
/* Para o pedido "medida". Só o laço principal mexe nestas contas, e é ele mesmo quem as lê. */
static long long vivo_soma, vivo_maior;

static long long agora(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec * 1000000000LL + t.tv_nsec;
}

static int no_laco(void) {
    if (principal < 0) principal = ligado && syscall(SYS_gettid) == getpid();
    return principal;
}

static void fechar_ciclo(long long fim) {
    long long ini = atomic_load_explicit(&acordou, memory_order_relaxed), d = fim - ini;
    if (!ini || d < 0) return;
    janela_t *j = &janelas[atomic_load_explicit(&ativa, memory_order_acquire)];
    long f = d / 500000;
    atomic_fetch_add_explicit(&j->faixa[f < FAIXAS ? f : FAIXAS - 1], 1, memory_order_relaxed);
    atomic_fetch_add_explicit(&j->soma, d, memory_order_relaxed);
    atomic_fetch_add_explicit(&j->ciclos, 1, memory_order_relaxed);
    if (d > atomic_load_explicit(&j->maior, memory_order_relaxed)) atomic_store_explicit(&j->maior, d, memory_order_relaxed);
    if (d > 33333333) atomic_fetch_add_explicit(&j->acima33, 1, memory_order_relaxed);
    if (d > 100000000) atomic_fetch_add_explicit(&j->acima100, 1, memory_order_relaxed);
    vivo_soma += d;
    if (d > vivo_maior) vivo_maior = d;
}

static void depois_de_dormir(long long antes, long long pedido) {
    long long t = agora();
    janela_t *j = &janelas[atomic_load_explicit(&ativa, memory_order_acquire)];
    atomic_fetch_add_explicit(&j->dormido, t - antes, memory_order_relaxed);
    if (t - antes > pedido) atomic_fetch_add_explicit(&j->atraso, t - antes - pedido, memory_order_relaxed);
    atomic_store_explicit(&acordou, t, memory_order_release);
}

int nanosleep(const struct timespec *req, struct timespec *rem) {
    if (!real_nanosleep) real_nanosleep = (int (*)(const struct timespec *, struct timespec *))dlsym(RTLD_NEXT, "nanosleep");
    if (!req || !no_laco()) return real_nanosleep(req, rem);
    long long t = agora();
    fechar_ciclo(t);
    atomic_store_explicit(&acordou, 0, memory_order_release);
    int r = real_nanosleep(req, rem), e = errno;
    depois_de_dormir(t, req->tv_sec * 1000000000LL + req->tv_nsec);
    errno = e;
    return r;
}

int usleep(useconds_t us) {
    if (!real_usleep) real_usleep = (int (*)(useconds_t))dlsym(RTLD_NEXT, "usleep");
    if (!no_laco()) return real_usleep(us);
    long long t = agora();
    fechar_ciclo(t);
    atomic_store_explicit(&acordou, 0, memory_order_release);
    int r = real_usleep(us), e = errno;
    depois_de_dormir(t, us * 1000LL);
    errno = e;
    return r;
}

static void escrever(const char *fim, const char *linha) {
    char nome[512], velho[520];
    struct stat s;
    snprintf(nome, sizeof nome, "%s%s", saida, fim);
    if (!__xstat(1, nome, &s) && s.st_size > LIMITE_ARQUIVO) {
        snprintf(velho, sizeof velho, "%s.1", nome);
        rename(nome, velho);
    }
    FILE *f = fopen(nome, "ae");
    if (!f) return;
    fputs(linha, f);
    fclose(f);
}

static double percentil(const unsigned *f, unsigned total, double p) {
    unsigned alvo = (unsigned)(total * p), soma = 0;
    for (int i = 0; i < FAIXAS; i++)
        if ((soma += f[i]) > alvo) return (i + 1) * 0.5;
    return FAIXAS * 0.5;
}

static double cpu_s(clockid_t c) {
    struct timespec t;
    return clock_gettime(c, &t) ? 0 : t.tv_sec + t.tv_nsec / 1e9;
}

static long memoria_mb(void) {
    long total, uso = 0;
    FILE *f = fopen("/proc/self/statm", "re");
    if (!f) return 0;
    if (fscanf(f, "%ld %ld", &total, &uso) != 2) uso = 0;
    fclose(f);
    return uso * (sysconf(_SC_PAGESIZE) / 1024) / 1024;
}

static void fechar_janela(long long duracao, double cpu) {
    static unsigned f[FAIXAS];
    int i = atomic_load(&ativa);
    janela_t *j = &janelas[i];
    atomic_store(&ativa, 1 - i);
    usleep(2000); /* deixa terminar uma soma que já tinha escolhido esta janela */
    for (int k = 0; k < FAIXAS; k++) f[k] = atomic_exchange(&j->faixa[k], 0);
    unsigned n = atomic_exchange(&j->ciclos, 0), a33 = atomic_exchange(&j->acima33, 0), a100 = atomic_exchange(&j->acima100, 0);
    double soma = atomic_exchange(&j->soma, 0) / 1e6, maior = atomic_exchange(&j->maior, 0) / 1e6;
    double atraso = atomic_exchange(&j->atraso, 0) / 1e3, seg = duracao / 1e9;
    atomic_store(&j->dormido, 0);
    char linha[400];
    snprintf(linha, sizeof linha,
             "{\"t\":%ld,\"seg\":%.1f,\"ciclos\":%u,\"media\":%.2f,\"p95\":%.1f,\"p99\":%.1f,\"max\":%.1f,\"acima33\":%u,"
             "\"acima100\":%u,\"ocupado\":%.1f,\"cpu\":%.1f,\"atraso_us\":%.0f,\"mem\":%ld}\n",
             (long)time(NULL), seg, n, n ? soma / n : 0, n ? percentil(f, n, .95) : 0, n ? percentil(f, n, .99) : 0, maior, a33,
             a100, soma / seg / 10, cpu / seg * 100, n ? atraso / n : 0, memoria_mb());
    escrever(".jsonl", linha);
}

/* Junta as páginas de 2 MB das áreas de memória do jogo, com uma pausa entre elas para não segurar o laço principal. */
#ifndef MADV_COLLAPSE
#define MADV_COLLAPSE 25
#endif
#define GRANDE (2UL << 20)
static void remontar(void) {
    static struct { unsigned long a, z; } area[4096];
    int n = 0;
    char l[512], perm[8], resto[256];
    unsigned long a, z;
    FILE *f = fopen("/proc/self/maps", "re");
    if (!f) return;
    while (n < 4096 && fgets(l, sizeof l, f)) {
        *resto = 0;
        if (sscanf(l, "%lx-%lx %7s %*s %*s %*s %255s", &a, &z, perm, resto) < 3) continue;
        a = (a + GRANDE - 1) & ~(GRANDE - 1);
        z &= ~(GRANDE - 1);
        if (!strncmp(perm, "rw-p", 4) && (!*resto || !strcmp(resto, "[heap]")) && z > a) area[n].a = a, area[n++].z = z;
    }
    fclose(f);
    for (int i = 0; i < n; i++)
        for (a = area[i].a; a < area[i].z; a += GRANDE) {
            if (atomic_load(&remontar_em) != 0) return; /* outro salvamento começou */
            unsigned char v[512];
            /* Só mexe onde já há bastante memória em uso: juntar uma área quase vazia gastaria memória à toa. */
            int usadas = 0;
            if (mincore((void *)a, GRANDE, v)) continue;
            for (int k = 0; k < 512; k++) usadas += v[k] & 1;
            if (usadas < 384) continue;
            if (madvise((void *)a, GRANDE, MADV_COLLAPSE) && errno == EINVAL) {
                /* O StarveJIT proíbe páginas grandes em parte da memória para não engasgar no meio de um ciclo. Aqui
                 * quem espera é este fio, não o jogo: libera, junta e devolve a proibição para as próximas. */
                madvise((void *)a, GRANDE, MADV_HUGEPAGE);
                madvise((void *)a, GRANDE, MADV_COLLAPSE);
                madvise((void *)a, GRANDE, MADV_NOHUGEPAGE);
            }
            struct timespec p = {0, 4000000};
            syscall(SYS_nanosleep, &p, NULL);
        }
}

/* Só observa. Um travamento é registrado quando termina, e também enquanto dura se passar de 30 s. */
static void *vigiar(void *nada) {
    (void)nada;
    setpriority(PRIO_PROCESS, syscall(SYS_gettid), 10); /* no Linux vale só para este fio */
    long long marco = agora(), preso = 0, avisado = 0;
    double cpu = cpu_s(CLOCK_PROCESS_CPUTIME_ID);
    char linha[200];
    for (;;) {
        struct timespec p = {0, VIGIA_NS};
        syscall(SYS_nanosleep, &p, NULL);
        long long t = agora(), ini = atomic_load_explicit(&acordou, memory_order_acquire);
        if (medir && preso && ini != preso) {
            /* o fim real fica entre a última verificação e agora: erro de até 0,1 s */
            snprintf(linha, sizeof linha, "{\"t\":%ld,\"jogo_s\":%.1f,\"ms\":%.0f}\n", (long)time(NULL),
                     (preso - inicio_ns) / 1e9, (t - preso) / 1e6);
            escrever(".travas", linha);
            preso = avisado = 0;
        }
        if (medir && ini && t - ini > trava_ns) {
            preso = ini;
            if (!avisado && t - ini > 30000000000LL) {
                snprintf(linha, sizeof linha, "{\"t\":%ld,\"jogo_s\":%.1f,\"ms\":%.0f,\"continua\":true}\n", (long)time(NULL),
                         (preso - inicio_ns) / 1e9, (t - preso) / 1e6);
                escrever(".travas", linha);
                avisado = 1;
            }
        }
        long long quando = atomic_load(&remontar_em);
        if (paginas && quando > 0 && t >= quando) {
            atomic_store(&remontar_em, 0);
            remontar();
            t = agora();
        }
        if (medir && t - marco >= JANELA_NS) {
            double c = cpu_s(CLOCK_PROCESS_CPUTIME_ID);
            fechar_janela(t - marco, c - cpu);
            marco = t;
            cpu = c;
        }
    }
    return NULL;
}

/* ---------- salvar em segundo plano ---------- */

#define PRAZO_S 25

static FILE *(*real_fopen)(const char *, const char *);
static int salvar_ligado, sou_filho, cano = -1;
static pid_t filho;
static long long nasceu;
static char mundo[600]; /* último arquivo de mundo que este processo abriu para gravar */

/* .../save/session/<sessão>/<0000000123> é o mundo; os dos jogadores ficam uma pasta abaixo. */
static int arquivo_de_mundo(const char *n) {
    const char *s = strstr(n, "/save/session/");
    if (!s || strlen(n) >= sizeof mundo) return 0;
    s = strchr(s + 14, '/');
    if (!s || !s[1]) return 0;
    for (s++; *s; s++)
        if (*s < '0' || *s > '9') return 0;
    return 1;
}

static uint64_t resumir(const char *nome, long long *bytes) {
    static unsigned char b[1 << 16];
    uint64_t h = 1469598103934665603ULL;
    ssize_t n;
    int f = open(nome, O_RDONLY | O_CLOEXEC);
    *bytes = -1;
    if (f < 0) return 0;
    for (*bytes = 0; (n = read(f, b, sizeof b)) > 0; *bytes += n)
        for (ssize_t i = 0; i < n; i++) h = (h ^ b[i]) * 1099511628211ULL;
    if (n < 0) *bytes = -1;
    close(f);
    return h;
}

static char conferido[120];

/* Na cópia dá tempo de garantir que o mundo chegou ao disco: o jogo não está esperando. */
static const char *conferir(long long esperado) {
    long long bytes = -1;
    int f = *mundo ? open(mundo, O_RDONLY | O_CLOEXEC) : -1;
    int certo = f >= 0 && !fsync(f);
    if (f >= 0) close(f);
    uint64_t h = certo ? resumir(mundo, &bytes) : 0;
    if (!certo || esperado <= 0 || bytes < esperado) return "erro";
    snprintf(conferido, sizeof conferido, "ok %lld %016llx", bytes, (unsigned long long)h);
    return "ok";
}

static void encerrar_copia(int certo) {
    char m[160] = "erro";
    if (certo && *conferido) snprintf(m, sizeof m, "%s %lld", conferido, (agora() - nasceu) / 1000000);
    ssize_t n = write(cano, m, strlen(m) + 1);
    _exit(n > 0 ? 0 : 1);
}

/* As travas que o jogo segurava na hora da cópia ficam marcadas com o número do fio original, e a cópia esperaria por
 * elas para sempre. Como ela só tem um fio de execução, nenhuma trava protege mais nada: aqui, e só na cópia, os
 * programas carregados passam a chamar funções que não fazem nada. O jogo original não é tocado. */
static int sem_trava(void) { return 0; }

static int soltar_travas(struct dl_phdr_info *o, size_t t, void *nada) {
    (void)t;
    (void)nada;
    const char *n = o->dlpi_name ? o->dlpi_name : "";
    if (strstr(n, "libc.so") || strstr(n, "ld-linux") || strstr(n, "vdso")) return 0;
    const ElfW(Dyn) *d = NULL;
    for (int i = 0; i < o->dlpi_phnum; i++)
        if (o->dlpi_phdr[i].p_type == PT_DYNAMIC) d = (const void *)(o->dlpi_addr + o->dlpi_phdr[i].p_vaddr);
    uintptr_t nomes = 0, simbolos = 0, rel[2] = {0, 0};
    size_t tam[2] = {0, 0};
    for (; d && d->d_tag != DT_NULL; d++) {
        uintptr_t p = d->d_un.d_ptr < o->dlpi_addr ? d->d_un.d_ptr + o->dlpi_addr : d->d_un.d_ptr;
        if (d->d_tag == DT_STRTAB) nomes = p;
        else if (d->d_tag == DT_SYMTAB) simbolos = p;
        else if (d->d_tag == DT_JMPREL) rel[0] = p;
        else if (d->d_tag == DT_PLTRELSZ) tam[0] = d->d_un.d_val;
        else if (d->d_tag == DT_RELA) rel[1] = p;
        else if (d->d_tag == DT_RELASZ) tam[1] = d->d_un.d_val;
    }
    if (!nomes || !simbolos) return 0;
    for (int k = 0; k < 2; k++)
        for (size_t i = 0; rel[k] && i < tam[k] / sizeof(ElfW(Rela)); i++) {
            const ElfW(Rela) *r = (const ElfW(Rela) *)rel[k] + i;
            unsigned long tipo = ELF64_R_TYPE(r->r_info);
            if (tipo != R_X86_64_JUMP_SLOT && tipo != R_X86_64_GLOB_DAT) continue;
            const char *s = (const char *)nomes + ((const ElfW(Sym) *)simbolos)[ELF64_R_SYM(r->r_info)].st_name;
            if (strcmp(s, "pthread_mutex_lock") && strcmp(s, "pthread_mutex_unlock") && strcmp(s, "pthread_mutex_trylock") &&
                strcmp(s, "pthread_mutex_timedlock"))
                continue;
            uintptr_t onde = o->dlpi_addr + r->r_offset, pagina = onde & ~(uintptr_t)4095;
            if (!mprotect((void *)pagina, 8192, PROT_READ | PROT_WRITE) || !mprotect((void *)pagina, 4096, PROT_READ | PROT_WRITE))
                *(void **)onde = (void *)sem_trava;
        }
    return 0;
}

static const char *copiar(void) {
    static char r[64];
    long livre = 0, total, uso = 0;
    char l[128];
    int c[2];
    if (filho || sou_filho) return "ocupado";
    FILE *f = real_fopen("/proc/meminfo", "re");
    while (f && fgets(l, sizeof l, f))
        if (sscanf(l, "MemAvailable: %ld", &livre) == 1) break;
    if (f) fclose(f);
    f = real_fopen("/proc/self/statm", "re");
    if (f && fscanf(f, "%ld %ld", &total, &uso) != 2) uso = 0;
    if (f) fclose(f);
    if (livre < uso * (sysconf(_SC_PAGESIZE) / 1024) / 2 + 300000) return "sem_memoria";
    if (pipe2(c, O_CLOEXEC)) return "erro";
    long long t = agora();
    pid_t p = fork();
    if (p < 0) {
        close(c[0]);
        close(c[1]);
        return "erro";
    }
    if (!p) {
        /* Só este fio de execução existe na cópia. Se ela travar ou cair, morre calada e o jogo salva normalmente. */
        static const int sinais[] = {SIGSEGV, SIGABRT, SIGBUS, SIGFPE, SIGILL, SIGTERM, SIGALRM};
        sigset_t nenhum;
        for (size_t i = 0; i < sizeof sinais / sizeof *sinais; i++) signal(sinais[i], SIG_DFL);
        signal(SIGINT, SIG_IGN);
        sigemptyset(&nenhum);
        pthread_sigmask(SIG_SETMASK, &nenhum, NULL);
        prctl(PR_SET_PDEATHSIG, SIGKILL);
        setpriority(PRIO_PROCESS, 0, 10); /* a partida vem primeiro */
        alarm(PRAZO_S);
        sou_filho = 1;
        principal = 0;
        ligado = 0;
        *mundo = *conferido = 0;
        nasceu = t;
        close(c[0]);
        cano = c[1];
        dl_iterate_phdr(soltar_travas, NULL);
        return "filho";
    }
    close(c[1]);
    cano = c[0];
    filho = p;
    nasceu = t;
    atomic_store(&remontar_em, -1); /* espera a cópia acabar */
    snprintf(r, sizeof r, "pai %lld", (agora() - t) / 1000);
    return r;
}

static const char *resultado(int esperar) {
    static char r[128];
    if (!filho) return "nenhum";
    long long resta = PRAZO_S * 1000LL + 2000 - (agora() - nasceu) / 1000000;
    struct pollfd p = {cano, POLLIN, 0};
    int n;
    do n = poll(&p, 1, esperar ? (resta > 0 ? (int)resta : 0) : 0);
    while (n < 0 && errno == EINTR);
    if (n == 0 && !esperar && resta > 0) return "rodando";
    ssize_t k = n > 0 ? read(cano, r, sizeof r - 1) : 0;
    r[k > 0 ? k : 0] = 0;
    if (k <= 0 || strncmp(r, "ok ", 3)) {
        strcpy(r, "erro");
        kill(filho, SIGKILL);
    }
    waitpid(filho, NULL, 0);
    close(cano);
    cano = -1;
    filho = 0;
    atomic_store(&remontar_em, agora() + 2000000000LL);
    return r;
}

static FILE *responder(const char *p) {
    static char vazio[2] = "?", r[160];
    const char *s = NULL;
    if (!strcmp(p, "medida")) {
        if (medir) {
            snprintf(r, sizeof r, "%lld %lld %lld %ld", agora() / 1000, vivo_soma / 1000, vivo_maior / 1000, memoria_mb());
            vivo_maior = 0;
            s = r;
        }
    } else if (!strcmp(p, "paginas")) s = paginas ? "sim" : NULL;
    else if (!salvar_ligado) s = NULL;
    else if (!strcmp(p, "existe")) s = "sim";
    else if (!strcmp(p, "salvar.copiar")) s = copiar();
    else if (!strcmp(p, "salvar.ver")) s = resultado(0);
    else if (!strcmp(p, "salvar.esperar")) s = resultado(1);
    else if (!strcmp(p, "salvar.resumo")) {
        long long b;
        uint64_t h = resumir(mundo, &b);
        snprintf(r, sizeof r, "%lld %016llx", b, (unsigned long long)h);
        s = r;
    } else if (sou_filho && !strncmp(p, "salvar.conferir.", 16)) s = conferir(atoll(p + 16));
    else if (sou_filho && !strncmp(p, "salvar.fim.", 11)) encerrar_copia(!strcmp(p + 11, "ok"));
    if (!s) s = vazio;
    return fmemopen((void *)s, strlen(s), "r");
}

static FILE *abrir(const char *nome, const char *modo) {
    if ((salvar_ligado || medir || paginas) && nome && modo) {
        const char *p = strrchr(nome, '/');
        if (p && !strncmp(p + 1, "otm.", 4)) return responder(p + 5);
        if (salvar_ligado && *modo == 'w' && arquivo_de_mundo(nome)) strcpy(mundo, nome);
    }
    return real_fopen(nome, modo);
}

FILE *fopen(const char *nome, const char *modo) {
    if (!real_fopen) real_fopen = (FILE * (*)(const char *, const char *)) dlsym(RTLD_NEXT, "fopen");
    return abrir(nome, modo);
}

FILE *fopen64(const char *nome, const char *modo) {
    if (!real_fopen) real_fopen = (FILE * (*)(const char *, const char *)) dlsym(RTLD_NEXT, "fopen");
    return abrir(nome, modo);
}

__attribute__((constructor)) static void iniciar(void) {
    char exe[512];
    ssize_t n = readlink("/proc/self/exe", exe, sizeof exe - 1);
    const char *s = getenv("OTIMIZADOR_SAIDA"), *l = getenv("OTIMIZADOR_TRAVA_MS");
    if (!real_fopen) real_fopen = (FILE * (*)(const char *, const char *)) dlsym(RTLD_NEXT, "fopen");
    if (n <= 0) return;
    exe[n] = 0;
    if (!strstr(exe, "dontstarve_dedicated_server")) return;
    const char *v = getenv("OTIMIZADOR_SALVAR");
    salvar_ligado = v && !strcmp(v, "1");
    v = getenv("OTIMIZADOR_PAGINAS");
    paginas = v && !strcmp(v, "1");
    medir = s && *s && strlen(s) < sizeof saida;
    if (!medir && !paginas) return;
    if (medir) strcpy(saida, s);
    if (l && atoi(l) > 0) trava_ns = atoi(l) * 1000000LL;
    inicio_ns = agora();
    if (paginas) atomic_store(&remontar_em, inicio_ns + PRIMEIRA_NS);
    sigset_t todos, antes;
    pthread_t fio;
    pthread_attr_t a;
    pthread_attr_init(&a);
    pthread_attr_setdetachstate(&a, PTHREAD_CREATE_DETACHED);
    pthread_attr_setstacksize(&a, 256 << 10);
    sigfillset(&todos);
    pthread_sigmask(SIG_BLOCK, &todos, &antes); /* os sinais continuam indo para o jogo */
    ligado = !pthread_create(&fio, &a, vigiar, NULL) && medir;
    pthread_sigmask(SIG_SETMASK, &antes, NULL);
    pthread_attr_destroy(&a);
}

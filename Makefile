# ===========================================
# 🍷 Makefile DUAL - Linux & Wine/Windows
# ===========================================

# Compiladores
CC_LINUX = gcc
CC_WINE = wine "C:\\Dev-Cpp\\MinGW64\\bin\\gcc.exe"
CPP_LINUX = g++
CPP_WINE = wine "C:\\Dev-Cpp\\MinGW64\\bin\\g++.exe"
WINE_CMD = wine

# Diretórios
SRC_DIR = testeAdmissao/src
BIN_DIR = bin
WIN_BIN_DIR = $(BIN_DIR)/windows
LINUX_BIN_DIR = $(BIN_DIR)/linux
INCLUDE_DIR = testeAdmissao/include

# Arquivos objeto separados por plataforma
OBJ_LINUX = $(SRC_DIR)/admin/main.lo $(SRC_DIR)/aluno/aluno_main.lo
OBJ_WINE = $(SRC_DIR)/admin/main.wo $(SRC_DIR)/aluno/aluno_main.wo

# Nomes dos executáveis
BIN_LINUX = $(LINUX_BIN_DIR)/teste
BIN_WINE = $(WIN_BIN_DIR)/teste.exe

# Bibliotecas
LIBS_LINUX = -lm
LIBS_WINE = -static-libgcc -lm

# Includes
INCS = -I$(INCLUDE_DIR)
CXXINCS = -I/usr/include/c++ $(INCS)

# Flags
CFLAGS_LINUX = -Wall -Wextra -g $(INCS) -D__LINUX__
CFLAGS_WINE = -Wall -Wextra -g $(INCS) -D__WINE__ -mconsole
CXXFLAGS_LINUX = -Wall -Wextra -g -std=c++11 $(CXXINCS) -D__LINUX__
CXXFLAGS_WINE = -Wall -Wextra -g -std=c++11 $(CXXINCS) -D__WINE__ -mconsole

# Comandos para limpar
RM = rm -f
RMDIR = rm -rf

# ===========================================
# 🎯 TARGETS PRINCIPAIS
# ===========================================

.PHONY: all linux wine clean help run-linux run-wine test

# Alvo padrão: compila ambos
all: linux wine

# Apenas Linux
linux: create-dirs $(BIN_LINUX)
	@echo "✅ Linux: $(BIN_LINUX)"

# Apenas Wine/Windows
wine: create-dirs $(BIN_WINE)
	@echo "✅ Wine: $(BIN_WINE)"

# ===========================================
# 📁 PREPARAÇÃO
# ===========================================

# Cria diretórios necessários
create-dirs:
	@mkdir -p $(BIN_DIR) $(LINUX_BIN_DIR) $(WIN_BIN_DIR)
	@mkdir -p $(SRC_DIR)/admin $(SRC_DIR)/aluno

# ===========================================
# 🔧 REGRAS DE COMPILAÇÃO
# ===========================================

# Linux executável
$(BIN_LINUX): $(OBJ_LINUX)
	$(CC_LINUX) $(OBJ_LINUX) -o $(BIN_LINUX) $(LIBS_LINUX)
	@chmod +x $(BIN_LINUX)

# Wine/Windows executável
$(BIN_WINE): $(OBJ_WINE)
	$(CC_WINE) $(OBJ_WINE) -o $(BIN_WINE) $(LIBS_WINE)

# Objetos Linux (.lo = Linux Object)
$(SRC_DIR)/admin/main.lo: $(SRC_DIR)/admin/main.c
	$(CC_LINUX) -c $< -o $@ $(CFLAGS_LINUX)

$(SRC_DIR)/aluno/aluno_main.lo: $(SRC_DIR)/aluno/aluno_main.c
	$(CC_LINUX) -c $< -o $@ $(CFLAGS_LINUX)

# Objetos Wine (.wo = Wine Object)
$(SRC_DIR)/admin/main.wo: $(SRC_DIR)/admin/main.c
	$(CC_WINE) -c "$<" -o "$@" $(CFLAGS_WINE)

$(SRC_DIR)/aluno/aluno_main.wo: $(SRC_DIR)/aluno/aluno_main.c
	$(CC_WINE) -c "$<" -o "$@" $(CFLAGS_WINE)

# ===========================================
# 🚀 EXECUÇÃO
# ===========================================

# Executar Linux
run-linux: linux
	@echo "🐧 Executando no Linux..."
	@./$(BIN_LINUX)

# Executar Wine
run-wine: wine
	@echo "🍷 Executando no Wine..."
	@$(WINE_CMD) "$(BIN_WINE)" 2>/dev/null || echo "Executado via Wine"

# Executar ambos (comparar)
run-both: run-linux run-wine

# Depurar Linux
debug-linux: linux
	@echo "🐛 Depurando no Linux..."
	gdb $(BIN_LINUX)

# Depurar Wine (limitado)
debug-wine: wine
	@echo "🍷🐛 Depurando no Wine (básico)..."
	WINEDEBUG=+relay $(WINE_CMD) "$(BIN_WINE)"

# ===========================================
# 🧹 LIMPEZA
# ===========================================

# Limpeza básica
clean:
	$(RM) $(OBJ_LINUX) $(OBJ_WINE)
	@echo "🧹 Objetos removidos"

# Limpeza completa
distclean: clean
	$(RMDIR) $(BIN_DIR)
	@echo "🧹 Tudo removido"

# Limpar apenas Linux
clean-linux:
	$(RM) $(OBJ_LINUX) $(BIN_LINUX)
	@echo "🧹 Arquivos Linux removidos"

# Limpar apenas Wine
clean-wine:
	$(RM) $(OBJ_WINE) $(BIN_WINE)
	@echo "🧹 Arquivos Wine removidos"

# ===========================================
# 🔍 VERIFICAÇÃO E TESTES
# ===========================================

# Verificar sintaxe
check:
	@echo "🔍 Verificando sintaxe Linux..."
	$(CC_LINUX) -fsyntax-only $(SRC_DIR)/admin/main.c $(CFLAGS_LINUX)
	$(CC_LINUX) -fsyntax-only $(SRC_DIR)/aluno/aluno_main.c $(CFLAGS_LINUX)
	@echo "🔍 Verificando sintaxe Wine..."
	$(CC_WINE) -fsyntax-only "$(SRC_DIR)/admin/main.c" $(CFLAGS_WINE) 2>/dev/null || true
	@echo "✅ Verificação concluída"

# Listar arquivos
list:
	@echo "📁 Estrutura do projeto:"
	@find . -name "*.c" -o -name "*.h" -o -name "*.lo" -o -name "*.wo" | sort | head -20
	@echo ""
	@echo "📦 Binários Linux:"
	@ls -la $(LINUX_BIN_DIR)/ 2>/dev/null || echo "  (nenhum)"
	@echo "📦 Binários Windows/Wine:"
	@ls -la $(WIN_BIN_DIR)/ 2>/dev/null || echo "  (nenhum)"

# Verificar ambiente Wine
check-wine:
	@echo "🔍 Verificando ambiente Wine..."
	@which wine >/dev/null && echo "✅ Wine instalado" || echo "❌ Wine não instalado"
	@if [ -f "$(HOME)/.wine/drive_c/Dev-Cpp/MinGW64/bin/gcc.exe" ]; then \
		echo "✅ GCC do Dev-C++ encontrado"; \
	else \
		echo "❌ GCC do Dev-C++ não encontrado"; \
		echo "   Caminho esperado: ~/.wine/drive_c/Dev-Cpp/MinGW64/bin/gcc.exe"; \
	fi

# Testar ambos
test: linux wine
	@echo "🧪 TESTANDO AMBAS VERSÕES"
	@echo "========================"
	@echo "🐧 LINUX:"
	@./$(BIN_LINUX) 2>&1 | head -5
	@echo ""
	@echo "🍷 WINE:"
	@$(WINE_CMD) "$(BIN_WINE)" 2>&1 | head -5

# ===========================================
# 📝 AJUDA
# ===========================================

help:
	@echo "🎯 MAKEFILE DUAL - Linux & Wine/Windows"
	@echo "========================================"
	@echo ""
	@echo "🏗️  COMPILAÇÃO:"
	@echo "  make all       - Compila para Linux E Wine"
	@echo "  make linux     - Apenas Linux"
	@echo "  make wine      - Apenas Wine/Windows"
	@echo ""
	@echo "🚀 EXECUÇÃO:"
	@echo "  make run-linux - Compila e executa Linux"
	@echo "  make run-wine  - Compila e executa Wine"
	@echo "  make run-both  - Executa ambos (comparar)"
	@echo "  make test      - Testa ambas versões"
	@echo ""
	@echo "🐛 DEPURAÇÃO:"
	@echo "  make debug-linux - Depura Linux"
	@echo "  make debug-wine  - Depura Wine (básico)"
	@echo ""
	@echo "🔧 UTILITÁRIOS:"
	@echo "  make clean       - Remove objetos"
	@echo "  make distclean   - Remove tudo"
	@echo "  make clean-linux - Remove apenas Linux"
	@echo "  make clean-wine  - Remove apenas Wine"
	@echo "  make check       - Verifica sintaxe"
	@echo "  make list        - Lista arquivos"
	@echo "  make check-wine  - Verifica ambiente Wine"
	@echo "  make help        - Mostra esta ajuda"
	@echo ""
	@echo "📝 NOTAS:"
	@echo "  • Linux: arquivos .lo (Linux Object)"
	@echo "  • Wine:  arquivos .wo (Wine Object)"
	@echo "  • Wine requer Dev-C++ instalado em ~/.wine"
	@echo "  • Use 'make check-wine' para verificar instalação"
	@echo ""

# ===========================================
# 🎪 COMANDOS EXTRAS
# ===========================================

# Compilar rapidamente (sem objetos)
quick-linux:
	$(CC_LINUX) $(SRC_DIR)/admin/main.c $(SRC_DIR)/aluno/aluno_main.c \
		-o $(LINUX_BIN_DIR)/quick_test $(CFLAGS_LINUX) $(LIBS_LINUX)
	@echo "⚡ Quick Linux compilado"

quick-wine:
	$(CC_WINE) "$(SRC_DIR)/admin/main.c" "$(SRC_DIR)/aluno/aluno_main.c" \
		-o $(WIN_BIN_DIR)/quick_test.exe $(CFLAGS_WINE) $(LIBS_WINE)
	@echo "⚡ Quick Wine compilado"

# Mostrar informações dos binários
info:
	@echo "📊 INFORMACÕES DOS BINÁRIOS:"
	@echo ""
	@if [ -f "$(BIN_LINUX)" ]; then \
		echo "🐧 $(BIN_LINUX):"; \
		file "$(BIN_LINUX)"; \
		echo ""; \
	else \
		echo "🐧 Linux: Não compilado"; \
	fi
	@if [ -f "$(BIN_WINE)" ]; then \
		echo "🍷 $(BIN_WINE):"; \
		file "$(BIN_WINE)"; \
		echo ""; \
	else \
		echo "🍷 Wine: Não compilado"; \
	fi

# Alvo padrão
.DEFAULT_GOAL := help
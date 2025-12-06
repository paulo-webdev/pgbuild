#!/usr/bin/env bash
set -euo pipefail

SRC_DIR=/usr/local/src/postgres-15
LOG_DIR=/workspace/logs

mkdir -p "${LOG_DIR}"

echo "===> Iniciando build do PostgreSQL em ${SRC_DIR}"
echo "===> Logs em ${LOG_DIR}"

cd "${SRC_DIR}"

# configure
echo "===> ./configure (como aluno)"
su - aluno -c "cd ${SRC_DIR} && ./configure --prefix=/usr/local/pgsql" \
  2>&1 | tee "${LOG_DIR}/pg_configure.log"

# make
echo "===> make (como aluno)"
su - aluno -c "cd ${SRC_DIR} && make -j$(nproc)" \
  2>&1 | tee "${LOG_DIR}/pg_make.log"

# make check
echo "===> make check (como aluno)"
su - aluno -c "cd ${SRC_DIR} && make check" \
  2>&1 | tee "${LOG_DIR}/pg_make_check.log"

# make install
echo "===> make install (como root)"
cd "${SRC_DIR}" && make install \
  2>&1 | tee "${LOG_DIR}/pg_make_install.log"

# build e install da extensão pg_buffercache
echo "===> make / make install da extensão pg_buffercache (como aluno/root)"
su - aluno -c "cd ${SRC_DIR}/contrib/pg_buffercache && make" \
  2>&1 | tee "${LOG_DIR}/pg_buffercache_make.log"

cd "${SRC_DIR}/contrib/pg_buffercache" && make install \
  2>&1 | tee "${LOG_DIR}/pg_buffercache_make_install.log"

echo "===> Build e instalação do PostgreSQL concluídos."
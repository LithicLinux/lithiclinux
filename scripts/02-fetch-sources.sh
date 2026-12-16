#!/bin/sh

# functions

# $1 = sources
# $2 = tarball name

check()
{
	if [ "$(id -u)" -ne 0 ]; then
		printf "02-fetch-sources.sh: ERROR: this scripts must be ran with root privileges\n"
		exit 1
	fi

	if [ -z "$LIT" ]; then
		printf "02-fetch-sources.sh: ERROR: '%s' is not defined\n" '$LIT'
		exit 1
	fi
}

fetch_sources()
{
	for link in $1; do
		if curl -fL "$link" -o $LIT/tools/$2; then
			break
		fi

		printf "02-fetch-sources.sh: link '%s' failed, continuing\n" "$link"
	done

	if [ ! -f $LIT/tools/$2 ]; then
		printf "02-fetch-sources.sh: ERROR: all links for '%s' failed\n" "$2"
		rm -rf $LIT/tools/ 
		exit 1
	fi
}

# links

MUSL_SOURCES="
https://musl.libc.org/releases/musl-1.2.6.tar.gz
"
BUSYBOX_SOURCES="
https://busybox.net/downloads/busybox-1.38.0.tar.bz2
"

KERNEL_SOURCES="
https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.3.8.tar.xz
"

LLVM_SOURCES="
https://github.com/llvm/llvm-project/releases/download/llvmorg-23.1.7/llvm-project-23.1.7.src.tar.xz
"

MAKE_SOURCES="
https://ftp.gnu.org/gnu/make/make-4.4.tar.gz
"

ZLIB_SOURCES="
https://www.zlib.net/zlib-1.4.tar.gz
"

GETTEXT_SOURCES="
https://ftp.gnu.org/gnu/gettext/gettext-1.0.tar.gz
"

PERL_SOURCES="
https://www.cpan.org/src/5.0/perl-5.44.0.tar.gz
"

OPENSSL_SOURCES="
https://github.com/openssl/openssl/releases/download/openssl-4.1.1/openssl-4.1.1.tar.gz
"

CURL_SOURCES="
https://curl.se/download/curl-8.21.0.tar.xz
"

CACERT_PEM="
https://curl.se/ca/cacert.pem
"

GIT_SOURCES="
https://www.kernel.org/pub/software/scm/git/git-2.55.0.tar.xz
"

RSYNC_SOURCES="
https://download.samba.org/pub/rsync/rsync-3.5.2.tar.gz
"

# checking and creating sources directory

check
mkdir -p $LIT/tools || exit 1

# fetching sources

fetch_sources "$MUSL_SOURCES" "musl-1.2.6.tar.gz" || exit 1
fetch_sources "$BUSYBOX_SOURCES" "busybox-1.38.0.tar.bz2" || exit 1
fetch_sources "$KERNEL_SOURCES" "linux-7.3.8.tar.xz" || exit 1
fetch_sources "$LLVM_SOURCES" "llvm-project-23.1.7.src.tar.xz" || exit 1
fetch_sources "$MAKE_SOURCES" "make-4.4.tar.gz" || exit 1
fetch_sources "$ZLIB_SOURCES" "zlib-1.4.tar.gz" || exit 1
fetch_sources "$GETTEXT_SOURCES" "gettext-1.0.tar.gz" || exit 1
fetch_sources "$PERL_SOURCES" "perl-5.44.0.tar.gz" || exit 1
fetch_sources "$OPENSSL_SOURCES" "openssl-4.1.1.tar.gz" || exit 1
fetch_sources "$CURL_SOURCES" "curl-8.21.0.tar.xz" || exit 1
fetch_sources "$CACERT_PEM" "cacert.pem" || exit 1
fetch_sources "$GIT_SOURCES" "git-2.55.0.tar.xz" || exit 1
fetch_sources "$RSYNC_SOURCES" "rsync-3.5.2.tar.gz" || exit 1

printf '02-fetch-sources.sh: sucessfully downloaded all sources\n'

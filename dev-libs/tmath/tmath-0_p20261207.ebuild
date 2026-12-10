# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.96.1"
inherit cargo flag-o-matic edo

DESCRIPTION="LaTeX math layout for Telegram Desktop in safe Rust"
HOMEPAGE="https://github.com/desktop-app/tmath"

# Packing crates:
# pycargoebuild -c -d "$PWD/distfiles" . bindgen/cpp/bindgen

MY_PV="1c7ec8b30ab24338a54c33b2f4209bdc4760e578"
SRC_URI="https://github.com/desktop-app/${PN}/archive/${MY_PV}.tar.gz -> ${PN}-${MY_PV:0:7}.tar.gz"
S="${WORKDIR}/${PN}-${MY_PV}"

# Make sure this number changes when any function signature changes
SV="${PV//_p/.}"

LICENSE="MIT"
SLOT="0/${SV}"
KEYWORDS="~amd64"

src_prepare() {
	sed -r \
		-e '/^\[lib\]$/,/^\[dependencies\]$/{s@^(crate-type) = .*@\1 = ["cdylib"]@}' \
		-i ffi/Cargo.toml || die

	sed -r \
		-e 's@^(members) = .*@\1 = ["engine", "ffi"]@' \
		-i Cargo.toml || die

	default
}

src_configure() {
	cargo_src_configure
}

src_compile() {
	local -Ix LDFLAGS
	append-ldflags -Wl,-soname,lib${PN}.so.${SV}
	cargo_src_compile --lib
}

src_install() {
	einstalldocs
	newlib.so "$(cargo_target_dir)"/lib${PN}_c.so lib${PN}.so.${SV}
	dosym lib${PN}.so.${SV} /usr/$(get_libdir)/lib${PN}.so
	insinto /usr/include/tmath
	doins include/${PN}.h
	doins -r replay/*
	# ref: https://github.com/desktop-app/cmake_helpers/blob/1a83ea88ff3efcbad4cb6dd723126e8ebe7c1879/external/tmath/CMakeLists.txt#L30
	# ref: (same, line 35)
	# ref: https://github.com/telegramdesktop/tdesktop/blob/dev/Telegram/build/docker/centos_env/Dockerfile#L1087
}

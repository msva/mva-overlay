# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.96.1"
inherit cargo flag-o-matic edo

DESCRIPTION="Rust library for running small models for speech recognition on device"
HOMEPAGE="https://github.com/dkaraush/tinyasr"

# Packing crates:
# pycargoebuild -c -d "$PWD/distfiles" . bindgen/cpp/bindgen

MY_PV="e034289132667fa8e87dd8d474a4dc59d447b2dc"
SRC_URI="https://github.com/dkaraush/${PN}/archive/${MY_PV}.tar.gz -> ${PN}-${MY_PV:0:7}.tar.gz"
S="${WORKDIR}/${PN}-${MY_PV}"

# Make sure this number changes when any function signature changes
SV="${PV//_p/.}"

LICENSE="GPL-3+"
SLOT="0/${SV}"
KEYWORDS="~amd64"

src_prepare() {
	sed -r \
		-e '/^\[lib\]$/,/^\[features\]$/{s@^(crate-type) = .*@\1 = ["cdylib"]@}' \
		-i Cargo.toml || die

	default
}

src_configure() {
	local myfeatures=(
		c-api
	)
	cargo_src_configure
}

src_compile() {
	local -Ix LDFLAGS
	append-ldflags -Wl,-soname,lib${PN}.so.${SV}
	cargo_src_compile --lib
}

src_install() {
	einstalldocs
	newlib.so "$(cargo_target_dir)"/lib${PN}.so lib${PN}.so.${SV}
	dosym lib${PN}.so.${SV} /usr/$(get_libdir)/lib${PN}.so
	insinto /usr/include
	doins include/${PN}.h
}

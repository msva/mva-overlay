# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.96.1"
inherit cargo flag-o-matic edo

DESCRIPTION="The Markdown parser of cmark-gfm in safe Rust, for Telegram Desktop"
HOMEPAGE="https://github.com/desktop-app/tmarkdown"

# Packing crates:
# pycargoebuild -c -d "$PWD/distfiles" . bindgen/cpp/bindgen

MY_PV="dd7cf4866be733acc1e22becc257143f4720c198"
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
	# append-ldflags -Wl,-soname,lib${PN}_c.so.${SV}
	cargo_src_compile --lib
}

src_install() {
	einstalldocs
	newlib.so "$(cargo_target_dir)"/lib${PN}_c.so lib${PN}.so.${SV}
	dosym lib${PN}.so.${SV} /usr/$(get_libdir)/lib${PN}.so
	# newlib.so "$(cargo_target_dir)"/lib${PN}_c.so lib${PN}_c.so.${SV}
	# dosym lib${PN}_c.so.${SV} /usr/$(get_libdir)/lib${PN}_c.so
	insinto /usr/include
	doins include/${PN}.h
}

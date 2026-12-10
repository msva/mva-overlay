# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit edo multiprocessing rust-toolchain

# NOTE: kludge for pkgcheck
cargo_eclass=cargo

DESCRIPTION="Rust library for drawing Lottie animations"
HOMEPAGE="https://dkaraush.github.io/tlottie"
if [[ ${PV} == 9999 ]]; then
	inherit git-r3 ${cargo_eclass}
	EGIT_REPO_URI="https://github.com/dkaraush/tlottie"
else
	inherit ${cargo_eclass}
	# MY_SHA=
	S="${WORKDIR}/${PN}-${MY_SHA:-${PV}}"
	SRC_URI="https://github.com/dkaraush/${PN}/archive/${MY_SHA:-v${PV}}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64"
	# TODO: others
fi

LICENSE="MIT"
SV="${PV}"
SLOT="0/${SV}"

src_unpack() {
	if [[ ${PV} == 9999 ]]; then
		git-r3_src_unpack
		cargo_live_src_unpack
	else
		cargo_src_unpack
	fi
}

src_prepare() {
	# Patch out optional dependencies (this package has no crate dependencies)
	sed -r \
		-e '/optional = true/d' \
		-e '/^no-std =/cno-std = []' \
		-e '/^\[lib\]$/,/^\[bin\]$/{s@^(crate-type) = .*@\1 = ["cdylib"]@}' \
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

# Copyright 2026 mva
# Distributed under the terms of the Public Domain or CC0 License

EAPI=8

CRATES="
	autocfg@1.5.1
	num-integer@0.1.47
	phf@0.13.1
	phf_shared@0.13.1
	proc-macro2@1.0.107
	quote@1.0.47
	rustc-hash@2.1.3
	seq-macro@0.3.6
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	siphasher@1.0.4
	syn@2.0.119
	syn@3.0.10
	tinyvec@1.13.3
	unicode-ident@1.0.27
	xsum@0.1.6
"

inherit cargo xdg cmake optfeature flag-o-matic toolchain-funcs

inherit patches
# ^ TODO: drop before moving to gentoo repo, and port to manual selection

inherit git-r3
# ^ TODO: conditional (only for 9999)? maybe port to tarballs before moving to gentoo repo.
EGIT_REPO_URI="https://github.com/telegramdesktop/tdesktop.git"
EGIT_SUBMODULES=(
	'*'
	-Telegram/ThirdParty/{xxHash,Catch,lz4,libdbusmenu-qt,fcitx{5,}-qt{,5},hime,hunspell,nimf,qt5ct,range-v3,wayland-protocols,plasma-wayland-protocols,xdg-desktop-portal,GSL,kimageformats,kcoreaddons,expected,cld3,QR,libcbor}
	# 👆 buildsystem anyway uses system ms-gsl if it is installed, so, no need for bundled, imho 🤷
)

DESCRIPTION="Official desktop client for Telegram"
HOMEPAGE="https://desktop.telegram.org"

SRC_URI="${CARGO_CRATE_URIS}"

LICENSE="BSD GPL-3-with-openssl-exception LGPL-2+ MIT Unicode-3.0"
SLOT="0"

if [[ "${PV}" = 9999* ]]; then
	EGIT_BRANCH="dev"
else
	# TODO: tarballs
	EGIT_COMMIT="v${PV}"
fi
# 👇 kludge for eix
[[ "${PV}" = 9999* ]] || KEYWORDS="~amd64 ~arm ~arm64 ~loong ~ppc64 ~riscv ~x86"
# 👆 kludge for eix

IUSE="custom-api-id +dbus debug +fonts lto pipewire pulseaudio +screencast test +wayland +webkit +X"
# +system-gsl

MYPATCHES=(
	"allow-disable-stories"
	"hide-banned"
	"hide-sponsored-messages"
	"wide-baloons"
	"chat-ids"
	"increase-limits"
	"ignore-restrictions"
)
USE_EXPAND_VALUES_TDESKTOP_PATCHES="${MYPATCHES[@]}"
for p in ${MYPATCHES[@]}; do
	IUSE="${IUSE} tdesktop_patches_${p}"
done

COMMON_DEPEND="
	!net-im/telegram-desktop-bin
	app-arch/lz4:=
	app-text/tmarkdown:=
	>=dev-cpp/abseil-cpp-20260817.0:=
	dev-cpp/ada
	dev-cpp/cld3:=
	dev-cpp/toomanycooks
	dev-libs/boost:=
	>=dev-libs/glib-2.77:2
	>=dev-libs/gobject-introspection-1.77
	dev-libs/libcbor:=
	dev-libs/libfmt:=
	dev-libs/libfido2:=
	dev-libs/openssl:=
	>=dev-libs/protobuf-27.2
	dev-libs/qr-code-generator:=
	dev-libs/tmath:=
	dev-libs/xxhash
	>=dev-qt/qtbase-6.5:6=[dbus?,gui,network,opengl,wayland?,widgets,X?]
	>=dev-qt/qtimageformats-6.5:6=
	>=dev-qt/qtsvg-6.5:6=
	>=dev-qt/qtshadertools-6.5:6=
	!fonts? ( media-fonts/open-sans )
	kde-frameworks/kcoreaddons:6=
	kde-frameworks/kimageformats:6=[avif,heif,jpegxl]
	media-libs/fontconfig:=
	media-libs/libjpeg-turbo:=
	media-libs/openal:=[pipewire=]
	media-libs/opus:=
	media-libs/rnnoise:=
	>=media-libs/tg_owt-0_pre20261209:=[pipewire(+)=,screencast=,X=]
	gui-libs/tlottie:=
	media-libs/tinyasr:0/0.20261125
	media-libs/tinylid:0/0.20261123
	media-video/ffmpeg:=[opus,vpx]
	app-text/tmarkdown:=
	>=net-libs/wallet-engine-telegram-0.0.7_p20261122:=
	sys-apps/hwloc:=
	sys-apps/xdg-desktop-portal:=
	virtual/minizip:=
	virtual/opengl
	pulseaudio? (
		!pipewire? ( media-sound/pulseaudio-daemon )
	)
	pipewire? (
		media-video/pipewire[sound-server(+)]
		!media-sound/pulseaudio-daemon
	)
	wayland? (
		>=dev-qt/qtwayland-6.5:6=[compositor(+),qml]
		kde-plasma/kwayland:=
		dev-libs/wayland-protocols:=
		dev-libs/plasma-wayland-protocols:=
	)
	webkit? ( wayland? (
		>=dev-qt/qtdeclarative-6.5:6
		>=dev-qt/qtwayland-6.5:6[compositor(+)]
		) )
	X? (
		x11-libs/libxcb:=
		x11-libs/xcb-util-keysyms
	)
"
	# dev-libs/libsigc++:2
	# >=dev-cpp/glibmm-2.77:2.68

# XXX: as of media-libs/tiny***:
# take a look here:
# https://github.com/telegramdesktop/tdesktop/blob/dev/Telegram/build/docker/centos_env/Dockerfile#L1053-L1061
# (may be moved, but) look for commit hashes of those libs, and check for MY_SHA in their ebuilds
# if they differs then version bump is needed (both here and their ebuilds)
# Unfortunately, tiny*** libs has unstable API and telegram did't compile with
# the most recent commits at the moment of addition
#
# XXX: 👆 qtwayland >= 6.10.0 missing 'compositor' USE-flag,
# and I'm not 100% sure if it really defaults to build wayland server
# (as in called in 6.9) anyway, or it moved somewhere outside dev-qt/*
# (as I didn't find it anymore)

RDEPEND="
	${COMMON_DEPEND}
	webkit? (
		|| (
			net-libs/webkit-gtk:6
			net-libs/webkit-gtk:4.1
		)
	)
"
DEPEND="
	${COMMON_DEPEND}
	>=dev-cpp/cppgir-2.0_p20260224
	dev-cpp/range-v3
	net-libs/tdlib:=[tde2e(-)]
	dev-cpp/expected
	dev-cpp/expected-lite
"
	# 👆tdlib builds static libs, and so tdesktop links statically, so, no need to be in RDEPEND
	#
	# system-expected? ( dev-cpp/expected-lite )
	# system-gsl? ( >=dev-cpp/ms-gsl-4.1 )
	# 👆 currently it's buildsystem anyway uses system one if it is anyhow installed
	# NOTE: dev-cpp/expected-lite used indirectly by a dev-cpp/cppgir header file
	# NOTE: sys-apps/hwloc is depended upon by dev-cpp/toomanycooks, but needs to
	#       cause SLOT rebuilds here, as dev-cpp/toomanycooks is header-only

BDEPEND="
	amd64? ( dev-lang/yasm )
	>=dev-build/cmake-3.16
	>=dev-cpp/cppgir-2.0_p20240315
	>=dev-cpp/ms-gsl-4.1
	dev-util/gdbus-codegen
	virtual/pkgconfig
	wayland? ( dev-util/wayland-scanner )
"

RESTRICT="!test? ( test )"

pkg_pretend() {
	for p in ${MYPATCHES[@]}; do
		if use "tdesktop_patches_${p}"; then
			tdesktop_patches_warn=1
		fi
	done

	if [[ -n "${tdesktop_patches_warn}" ]]; then
		ewarn "!!!!!!!!!!!!!!!!!!!!!!!!!"
		ewarn "!!!!!!!! WARNING !!!!!!!!"
		ewarn "!!!!!!!!!!!!!!!!!!!!!!!!!"
		ewarn "You have enabled some custom patches!"
		ewarn "Some of them can violate TOS of Telegram and can (but non necessary will) lead to ban of your account on TG main network."
		ewarn "Please, be careful."
		einfo "Also, note that none of that patches have any chance to be ported to ${PN} ebuild in Gentoo repo"
	fi

	if [[ ${MERGE_TYPE} != binary ]]; then
		if use custom-api-id; then
			if [[ -n "${TELEGRAM_CUSTOM_API_ID}" ]] && [[ -n "${TELEGRAM_CUSTOM_API_HASH}" ]]; then
				einfo ""
				einfo "${P} was built with your custom ApiId and ApiHash"
				einfo ""
			else
				eerror ""
				eerror "It seems you did not set one or both of TELEGRAM_CUSTOM_API_ID and TELEGRAM_CUSTOM_API_HASH variables,"
				eerror "which are required for custom-api-id USE-flag."
				eerror "You can set them either in:"
				eerror "- /etc/portage/make.conf (globally, so all applications you'll build will see that ID and HASH"
				eerror "- /etc/portage/env/${CATEGORY}/${PN} (privately for this package builds)"
				eerror ""
				die "You should correctly set both TELEGRAM_CUSTOM_API_ID and TELEGRAM_CUSTOM_API_HASH variables"
			fi
		fi
		if has ccache ${FEATURES}; then
			ewarn "ccache does not work with ${PN} out of the box"
			ewarn "due to usage of precompiled headers"
			ewarn "check bug https://bugs.gentoo.org/715114 for more info"
			ewarn
		fi
		if tc-is-clang && [[ $(tc-get-cxx-stdlib) = libstdc++ ]]; then
			ewarn "this package frequently fails to compile with clang"
			ewarn "in combination with libstdc++."
			ewarn "please use libc++, or build this package with gcc."
			ewarn "(if you have a patch or a fix, please open a"
			ewarn "bug report about it)"
			ewarn
		fi
	fi
}

src_unpack() {
	# use system-gsl && EGIT_SUBMODULES+=(-Telegram/ThirdParty/GSL)

#	# XXX: maybe de-unbundle those? Anyway, they're header-only libraries...
#	#  Moreover, upstream recommends to use bundled versions to avoid artefacts 🤷

#	use system-expected && EGIT_SUBMODULES+=(-Telegram/ThirdParty/expected)

	cargo_src_unpack # cargo_live_src_unpack ?
	git-r3_src_unpack
}

src_prepare() {
	# Happily fail if libraries aren't found...
	find -type f \( -name 'CMakeLists.txt' -o -name '*.cmake' \) \
		\! -path './Telegram/lib_webview/CMakeLists.txt' \
		\! -path './cmake/external/kcoreaddons/CMakeLists.txt' \
		\! -path './cmake/external/lz4/CMakeLists.txt' \
		\! -path './cmake/external/opus/CMakeLists.txt' \
		\! -path './cmake/external/xxhash/CMakeLists.txt' \
		\! -path './cmake/external/qt/package.cmake' \
		\! -path './cmake/external/minizip/CMakeLists.txt' \
		\! -path './cmake/external/tmc/CMakeLists.txt' \
		-print0 | xargs -0 sed -i \
		-e '/pkg_check_modules(/s/[^ ]*)/REQUIRED &/' \
		-e '/find_package(/s/)/ REQUIRED)/' \
		-e '/find_library(/s/)/ REQUIRED)/' || die
		# \! -path "./cmake/external/expected/CMakeLists.txt" \
		# \! -path './cmake/external/kimageformats/CMakeLists.txt' \
	# Make sure to check the excluded files for new
	# CMAKE_DISABLE_FIND_PACKAGE entries.

	# Some packages are found through pkg_check_modules, rather than find_package
	sed -e '/find_package(lz4 /d' -i cmake/external/lz4/CMakeLists.txt || die
	sed -e '/find_package(Opus /d' -i cmake/external/opus/CMakeLists.txt || die
	sed -e '/find_package(xxHash /d' -i cmake/external/xxhash/CMakeLists.txt || die

	# Greedily remove ThirdParty directories, keep only ones that interest us
	local keep=(
		libprisma  # Telegram-specific library, no stable releases
		tgcalls  # Telegram-specific library, no stable releases
		# xdg-desktop-portal  # Only a few xml files are used with gdbus-codegen
		MicroTeX # XXX: maybe unbundle too?
		# TooManyCooks # XXX: also candiate for unbundling
		zxcvbn  # TODO: Unbundleable, but hardcoded in cmakelists
						#       see Telegram/cmake/lib_zxcvbn.cmake

		# Widgets
		twidget # Telegram-specific fork of litehtml, no stable releases
		widget-sandbox  # Telegram-specific library
		nova-safe # Telegram-specific fork of Nova JavaScript engine, no stable releases
		tmarkdown # Telegram-specific homegrown (NIH-syndromed) markdown library, superseded cmark-gfm
	)
	for x in Telegram/ThirdParty/*; do
		has "${x##*/}" "${keep[@]}" || {
			einfo "Removing ${x} from bundle"
			rm -r "${x}"
		}	|| die
	done

	# These libraries are used only for bundled ffmpeg, and don't need to be
	# available during build.
	: > cmake/external/openh264/CMakeLists.txt || die
	: > cmake/external/vpx/CMakeLists.txt || die

	# Control libdispatch dependency from here, as there's no
	# CMAKE_DISABLE_FIND_PACKAGE for find_library
	: > cmake/external/dispatch/CMakeLists.txt || die

	# This library is only ever used during development
	: > cmake/external/tdesktop_rust/CMakeLists.txt || die

	# Control QtDBus dependency from here, to avoid messing with QtGui.
	if ! use dbus; then
		sed -e '/find_package(Qt[^ ]* OPTIONAL_COMPONENTS/s/DBus *//' \
			-i cmake/external/qt/package.cmake || die
	fi

	# Use system xdg-portal things
	sed -r \
		-e '/generate_dbus\([^ ]*\ org.freedesktop.portal/{s@\$\{third_party_loc\}/xdg-desktop-portal/data@/usr/share/dbus-1/interfaces@}' \
		-i "${S}/Telegram/lib_base/CMakeLists.txt" "${S}/Telegram/CMakeLists.txt" || die

	# Control automagic dep only needed when USE="webkit wayland"
	if ! use webkit || ! use wayland; then
		sed -e 's/QT_CONFIG(wayland_compositor_quick)/0/' \
			-i Telegram/lib_webview/webview/platform/linux/webview_linux_compositor.h || die
	fi

	## Control automagic dependency on KF6WindowSystem, through USE=wayland
	## This dependency is only used for its KWaylandExtras module.
	#if ! use wayland; then
	# == Disabled for now, until -DDESKTOP_APP_DISABLE_PRIVATE_QT_API can be used.
	# 	 This dependency is only used in that build mode.
	# 	 Be sure to add "wayland? ( kde-frameworks/kwindowsystem:6[wayland] )"
	# 	   to the CDEPEND vairable, if enabling this.
	if true; then
		sed -e '/find_package(KF${QT_VERSION_MAJOR}WindowSystem /d' \
			-i Telegram/lib_base/CMakeLists.txt || die
	fi

	# Shut the CMake 4 QA checker up by removing unused CMakeLists files
	rm cmake/external/glib/cppgir/expected-lite/example/CMakeLists.txt || die
	rm cmake/external/glib/cppgir/expected-lite/test/CMakeLists.txt || die
	rm cmake/external/glib/cppgir/expected-lite/CMakeLists.txt || die

	sed -e "\:-DHELPER_CARGO_HOME=:s:\$[^\)]*:'${CARGO_HOME}':" \
		-i Telegram/cmake/lib_widget_helper_rust.cmake || die

	patches_src_prepare
# cmake_src_prepare
#	^ to be used when will be ported to gentoo repo
}

src_configure() {
	append-flags '-fpch-preprocess' # ccache compatibility.
	# ^ see https://bugs.gentoo.org/715114

	# Having user paths sneak into the build environment through the
	# XDG_DATA_DIRS variable causes all sorts of weirdness with cppgir:
	# - bug 909038: can't read from flatpak directories (fixed upstream)
	# - bug 920819: system-wide directories ignored when variable is set
	export XDG_DATA_DIRS="${EPREFIX}/usr/share"

	# Evil flag (bug #919201)
	filter-flags -fno-delete-null-pointer-checks

	# The ABI of media-libs/tg_owt breaks if the -DNDEBUG flag doesn't keep
	# the same state across both projects.
	# See https://bugs.gentoo.org/866055
	filter-flags '-DDEBUG' # produces bugs in bundled forks of 3party code
	append-cppflags '-DNDEBUG' # Telegram sets that in code

	use lto && (
		append-flags '-flto'
		append-ldflags '-flto'
	)
	local mycxxflags=(
		${CXXFLAGS}
		-Wno-error=deprecated-declarations
		-Wno-deprecated-declarations
		-Wno-switch
		-DLIBDIR="$(get_libdir)"
		-DTDESKTOP_DISABLE_AUTOUPDATE
	)

	local no_webkit_wayland=$(use webkit && use wayland && echo no || echo yes)
	local use_webkit_wayland=$(use webkit && use wayland && echo yes || echo no)
	local mycmakeargs=(
		-DQT_VERSION_MAJOR=6
		-DDESKTOP_APP_DISABLE_QT_PLUGINS=ON

		# Use in the future, currently breaks some silly things.
		# This would allow us to remove the '=' in dev-qt/qtbase:6=,
		#   avoiding needless rebuilds of this already massive app.
		#-DDESKTOP_APP_DISABLE_PRIVATE_QT_API=ON

		# Override new cmake.eclass defaults (https://bugs.gentoo.org/921939)
		# Upstream never tests this any other way
		-DCMAKE_DISABLE_PRECOMPILE_HEADERS=OFF

		# Control automagic dependencies on certain packages
		## Header-only lib, some git version.
		# -DCMAKE_DISABLE_FIND_PACKAGE_tl-expected=ON

		# Control automagic dependencies on certain packages
		## These libraries are only used in lib_webview, for wayland
		## See Telegram/lib_webview/webview/platform/linux/webview_linux_compositor.h
		-DCMAKE_DISABLE_FIND_PACKAGE_Qt6Quick=${no_webkit_wayland}
		-DCMAKE_DISABLE_FIND_PACKAGE_Qt6QuickWidgets=${no_webkit_wayland}
		-DCMAKE_DISABLE_FIND_PACKAGE_Qt6WaylandCompositor=${no_webkit_wayland}

		# Make sure dependencies that aren't patched to be REQUIRED in
		# src_prepare, are found.  This was suggested to me by the telegram
		# devs, in lieu of having explicit flags in the build system.
		-DCMAKE_REQUIRE_FIND_PACKAGE_Qt6DBus=$(usex dbus)
		-DCMAKE_REQUIRE_FIND_PACKAGE_Qt6Quick=${use_webkit_wayland}
		-DCMAKE_REQUIRE_FIND_PACKAGE_Qt6QuickWidgets=${use_webkit_wayland}
		-DCMAKE_REQUIRE_FIND_PACKAGE_Qt6WaylandCompositor=${use_webkit_wayland}

		# -DCMAKE_DISABLE_FIND_PACKAGE_KF6CoreAddons=ON

		-DCMAKE_CXX_FLAGS:="${mycxxflags[*]}"

		# Upstream does not need crash reports from custom builds anyway
		-DDESKTOP_APP_DISABLE_CRASH_REPORTS=ON

		# -DDESKTOP_APP_USE_ENCHANT=$(usex enchant)  # enables enchant and disables hunspell

		# Unbundling:
		-DDESKTOP_APP_USE_PACKAGED=ON # Main

		# -DDESKTOP_APP_DISABLE_X11_INTEGRATION=$(usex !X) # removed upstream
		# -DDESKTOP_APP_DISABLE_WAYLAND_INTEGRATION="$(usex !wayland)" # also removed, but we add it by patch

		$(usex lto "-DCMAKE_INTERPROCEDURAL_OPTIMIZATION=ON" '')

		-DTDESKTOP_API_TEST=$(usex test)

		## Use system fonts instead of bundled ones
		-DDESKTOP_APP_USE_PACKAGED_FONTS=$(usex !fonts)

		# Build against patched wallet-engine
		-DDESKTOP_APP_WALLET_ENGINE_LIBRARY="${ESYSROOT}/usr/$(get_libdir)/libwallet_engine-telegram.so"
		-DDESKTOP_APP_WALLET_ENGINE_INCLUDE_DIR="${ESYSROOT}/usr/include/wallet_engine-telegram"

		-DDESKTOP_APP_TINYASR_LIBRARY="${ESYSROOT}/usr/$(get_libdir)/libtinyasr.so"
		-DDESKTOP_APP_TINYLID_LIBRARY="${ESYSROOT}/usr/$(get_libdir)/libtinylid.so"
		-DDESKTOP_APP_TMARKDOWN_LIBRARY="${ESYSROOT}/usr/$(get_libdir)/libtmarkdown.so"
		-DDESKTOP_APP_TMATH_LIBRARY="${ESYSROOT}/usr/$(get_libdir)/libtmath.so"
		-DDESKTOP_APP_TMATH_INCLUDE_DIR="${ESYSROOT}/usr/include/tmath"
		# NOTE: 👆 installs alot of shit which is required to be installed
		# there because of shit in tg's cmake, but not suitable
		# for plain /usr/include, so using subdir for now
		# ref: https://github.com/desktop-app/cmake_helpers/blob/1a83ea88ff3efcbad4cb6dd723126e8ebe7c1879/external/tmath/CMakeLists.txt#L30
		# ref: (same, line 35)
		# ref: https://github.com/telegramdesktop/tdesktop/blob/dev/Telegram/build/docker/centos_env/Dockerfile#L1087

		# Snapcraft (snap, flatpack, whatever) API keys:
		# As of my discussion with John Preston, he specifically asked TG servers owners to never ban snap's keys:
		# TODO: (!!!!!!!) Ask Gentoo Council (or whatever) to get "official" Gentoo keys.
		-DTDESKTOP_API_ID=$(usex custom-api-id "${TELEGRAM_CUSTOM_API_ID}" "611335")
		-DTDESKTOP_API_HASH=$(usex custom-api-id "${TELEGRAM_CUSTOM_API_HASH}" "d524b414d21f4d37f08684c1df41ac9c")
	)
	cmake_src_configure
}

src_compile() {
	# The cppgir program causes the gen/gio/_types.hpp file to be updated.
	# Since this program can usually be invoked anywhere in the build process,
	# running it *after* some files depending on the header have been compiled
	# causes Telegram to be linked again during src_install().  This is a slow
	# process (especially with LTO), so we try to avoid it by running all
	# cppgir targets upfront.
	cmake_build $("${CMAKE_BINARY}" --build "${BUILD_DIR}" -t help | sed -n '/^[^/]*_cppgir:/s/:.*//p')
	# Normal build
	cmake_build
	# There's a bug where sometimes, it will rebuild/relink during src_install
	# Make sure that happens here, instead.
	cmake_build # Just in case, should say "no work to do"
}

pkg_preinst() {
	xdg_pkg_preinst
}

pkg_postinst() {
	xdg_pkg_postinst
	if ! use X && ! use screencast; then
		ewarn "both the 'X' and 'screencast' USE flags are disabled, screen sharing won't work!"
		ewarn
	fi
	optfeature_header
	optfeature "AVIF, HEIF and JpegXL image support" kde-frameworks/kimageformats[avif,heif,jpegxl]
}

pkg_postrm() {
	xdg_pkg_postrm
}

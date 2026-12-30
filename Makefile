# aragain: build, test and package.
#
#   make toolchain            select the host's GNAT for this workspace
#                             (once)
#   make ROSE_SDK=DIR         build aragain for Rose (alr build)
#   make test                 play Zork I on the host, compare the transcript
#   make ROSE_SDK=DIR package build/packages/ARCH/game-aragain-VERSION.zip
#
# Building for Rose needs ROSE_SDK, an unpacked rose-sdk archive
# (blancolioni/rose ADR 0076; a Rose tree makes one with make ARCH=...
# sdk, and each release attaches one for each architecture), and idle,
# Rose's IDL compiler (IDLE, or idle on the path). The SDK is for one
# architecture, which is the one aragain is built for. make test needs
# neither.

IDLE ?= idle

VERSION := $(shell sed -n 's/.*Version *=> *"\(.*\)".*/\1/p' idl/game-aragain.idl)
# What the package is, for its manifest (blancolioni/rose ADR 0077,
# section 1; rose#2420): its declaration's Summary, and its Keywords as
# words, which make-package requires.
SUMMARY := $(shell sed -n 's/.*Summary *=> *"\(.*\)".*/\1/p' idl/game-aragain.idl)
comma := ,
KEYWORDS := $(subst $(comma), ,$(shell sed -n 's/.*Keywords *=> *"\(.*\)".*/\1/p' idl/game-aragain.idl))

ifdef ROSE_SDK
# ARCH, USER_IDLE, GPRBUILD_CARGS and GPR_PROJECT_PATH, which gives
# aragain.gpr the SDK's sdk.gpr; it stops if this GCC isn't the SDK's.
include $(ROSE_SDK)/mk/sdk.mk
export ROSE_SDK
endif

PACKAGE = build/packages/$(ARCH)/game-aragain-$(VERSION).zip
PACKAGED = build/$(ARCH)/package/aragain

# The key that signs the package: by default a test key, which the SDK's
# make-package-key makes the first time. Only a Rose that trusts the key
# installs the package: a release is signed again with the Rose release
# key (blancolioni/rose ADR 0077, section 7). KEY names the key's files
# without their .key and .public.
KEY ?= build/package-keys/test

.PHONY: all build generate test package toolchain check-sdk clean

all: build

toolchain:
	alr -n toolchain --select --local gnat_external gprbuild

check-sdk:
	@test -n "$(ROSE_SDK)" || { \
	    echo "ROSE_SDK is not set: set it to an unpacked rose-sdk archive"; \
	    exit 1; }

# alr build runs generate first (alire.toml's pre-build action).
build: check-sdk
	alr -n build -- $(GPRBUILD_CARGS)

generate: check-sdk
	mkdir -p build/generated
	$(USER_IDLE) -I idl idl/game-aragain.idl idl/game-aragain-aragain.idl

test:
	cd tests && alr -n build
	cd tests && ./build/test_aragain zork1.z3 zork1.commands \
	    | diff -u zork1.expected -

build/package-keys/test.key:
	mkdir -p $(dir $@)
	python3 $(ROSE_SDK)/scripts/make-package-key --test $(basename $@)

# make-package reads the Rose series and interface level from the SDK,
# which is laid out as the Rose tree is, so it runs there.
package: build $(KEY).key
	test -n "$(VERSION)" || { echo "idl/game-aragain.idl has no Version"; exit 1; }
	mkdir -p $(dir $(PACKAGED)) $(dir $(PACKAGE))
	strip -o $(PACKAGED) build/$(ARCH)/bin/aragain
	cd $(ROSE_SDK) && python3 ./scripts/make-package $(abspath $(PACKAGE)) \
	    --package Game.Aragain --version $(VERSION) \
	    --summary "$(SUMMARY)" $(foreach k,$(KEYWORDS),--keyword $(k)) \
	    --key $(abspath $(KEY)).key --target $(ARCH) \
	    --command aragain=$(abspath $(PACKAGED))
	cd $(ROSE_SDK) && python3 ./scripts/check-package \
	    --key $(abspath $(KEY)).public $(abspath $(PACKAGE))

clean:
	rm -rf build tests/build

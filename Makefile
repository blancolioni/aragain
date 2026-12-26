# aragain: build, test and package.
#
#   make rose ROSE_ROOT=DIR   link rose to DIR, a built Rose tree (once)
#   make toolchain            select the host's GNAT for this workspace
#                             (once)
#   make                      build aragain for Rose (alr build)
#   make test                 play Zork I on the host, compare the transcript
#   make package              build/packages/ARCH/games-aragain-VERSION.zip
#
# Building for Rose needs the link rose, to a Rose tree whose userland
# run-time system and library are built (in the Rose tree: make ARCH=...
# config interfaces version user-library), and idle, Rose's IDL compiler
# (IDLE, or idle on the path). make test needs neither. The link stands
# in for the Rose SDK until it is released (blancolioni/rose#2241); then
# it names the unpacked SDK.

ARCH ?= x86_64
export ARCH
IDLE ?= idle

VERSION := $(shell sed -n 's/.*Version *=> *"\(.*\)".*/\1/p' idl/games-aragain.idl)
PACKAGE := build/packages/$(ARCH)/games-aragain-$(VERSION).zip
PACKAGED := build/$(ARCH)/package/aragain

# The key that signs the package: by default the Rose tree's test key,
# which a Rose built from that tree trusts. KEY names the key's files
# without their .key and .public.
KEY ?= rose/build/package-keys/test

.PHONY: all build generate test package toolchain rose check-rose clean

all: build

rose:
	@test -n "$(ROSE_ROOT)" || { echo "make rose ROSE_ROOT=DIR: DIR is a built Rose tree"; exit 1; }
	ln -sfn $(abspath $(ROSE_ROOT)) rose

toolchain:
	alr -n toolchain --select --local gnat_external gprbuild

check-rose:
	@test -d rose/ || { echo "no link rose: make rose ROSE_ROOT=DIR"; exit 1; }
	@test -d rose/rts/user/build/$(ARCH)-rose || { \
	    echo "rose has no userland run-time system for $(ARCH)"; exit 1; }
	@test -d rose/build/$(ARCH)/user/library/lib || { \
	    echo "rose has no userland library for $(ARCH)"; exit 1; }

# alr build runs generate first (alire.toml's pre-build action).
build: check-rose
	alr -n build -- -cargs -gno-record-gcc-switches

generate: check-rose
	mkdir -p build/generated
	$(IDLE) --target user -I rose/interfaces -o build/generated \
	    -I idl idl/games-aragain.idl idl/games-aragain-aragain.idl

test:
	cd tests && alr -n build
	cd tests && ./build/test_aragain zork1.z3 zork1.commands \
	    | diff -u zork1.expected -

rose/build/package-keys/test.key:
	$(MAKE) -C rose build/package-keys/test.key

# make-package reads the Rose series and interface level from the tree it
# runs in.
package: build $(KEY).key
	test -n "$(VERSION)" || { echo "idl/games-aragain.idl has no Version"; exit 1; }
	mkdir -p $(dir $(PACKAGED)) $(dir $(PACKAGE))
	strip -o $(PACKAGED) build/$(ARCH)/bin/aragain
	cd rose/ && python3 ./scripts/make-package $(abspath $(PACKAGE)) \
	    --package Games.Aragain --version $(VERSION) \
	    --key $(abspath $(KEY)).key --target $(ARCH) \
	    --command aragain=$(abspath $(PACKAGED))
	cd rose/ && python3 ./scripts/check-package \
	    --key $(abspath $(KEY)).public $(abspath $(PACKAGE))

clean:
	rm -rf build tests/build

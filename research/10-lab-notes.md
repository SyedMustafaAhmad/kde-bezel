# Lab notes: hands-on tests against a real Plasma userland

Verified against: Plasma (being confirmed in the rig) · Researched: 2027-01-01

> Status: IN PROGRESS. This file is saved incrementally; sections marked TODO are not done yet.

## Key takeaways for Bezel

- TODO (filled in as experiments complete)

## Rig

- Host: Ubuntu 24.04 virtual machine, root, no GPU (`/dev/dri` absent), no KVM, 4 cores, 15 GiB RAM.
- Approach A (Arch Linux bootstrap chroot) is being attempted first.
- Bootstrap image: `archlinux-bootstrap-x86_64.tar.zst` from https://geo.mirror.pkgbuild.com/iso/latest/ (2027.01.01 snapshot),
  sha256 `6f1a49a4032e737ef5b48e7b111a12046d5599f8069844b8caf4cbf573985297` as published in `sha256sums.txt` there.

## E1. Installed layouts

TODO

## E2. Global Theme apply semantics (CORE)

TODO

## E3. Headless session and layout scripting

TODO

## E4. Wallpapers

TODO

## E5. Packaging details

TODO

## E6. Small checks

TODO

## How to rebuild this rig

TODO

## How this rig could become Bezel's automated test and screenshot harness

TODO

## Recommendations for Bezel

TODO

## Open questions and things to test

TODO

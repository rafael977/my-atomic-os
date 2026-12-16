# my-atomic-os

A Fedora 45 Atomic image for this machine, built with BlueBuild. It uses
[BlueBuild's Fedora base NVIDIA open image](https://github.com/blue-build/base-images),
Umbriel, Noctalia, Noctalia Greeter and greetd. Luciole, Ghostty and Zsh are included.
The image is intentionally a minimal desktop rather than Kinoite; select Umbriel
in the greeter. The package list and session setup follow `../setup-scripts`. Fedora’s `fonts`,
`system-tools`, and `networkmanager-submodules` groups are installed with their
default packages, alongside the explicitly requested Noto CJK fonts.

The base provides the NVIDIA driver with open kernel modules for the RTX 4060 Ti
and NVIDIA userspace. The recipe includes firmware for Intel Wi-Fi/Bluetooth,
Realtek Ethernet, NVIDIA, Intel audio and Intel CPU microcode. This machine's
Intel Wi-Fi and RTL8125 Ethernet already use the kernel's `iwlwifi` and `r8169`
drivers; no additional third-party network driver is needed. `fwupd` is included
for supported device firmware updates. USB hardware could not be enumerated in
the build environment, so additional peripherals may need extra packages.

## Build and publish

1. Create a GitHub repository for these files. Follow [BlueBuild's signing
   setup](https://blue-build.org/how-to/cosign/) to generate `cosign.pub`, add
   the private key as the `SIGNING_SECRET` Actions secret, and commit only the
   public key. Enable Actions and allow it to write packages. The workflow builds
   pull requests and publishes signed images on pushes and a weekly schedule (Fridays at 06:20 UTC).
2. Push the repository and check that the Actions build succeeds. The image is
   `ghcr.io/<github-owner>/my-atomic-os:latest`; make the package public if this
   machine should pull it without registry authentication.
3. Alternatively, install the [BlueBuild CLI](https://blue-build.org/how-to/local/)
   and run `bluebuild build ./recipes/recipe.yml` to test locally. A successful
   image build and a test boot are necessary before relying on the image.

Terra provides `noctalia-greeter` and Ghostty. Its release RPM is bootstrapped over
HTTPS with GPG verification disabled, as in the upstream installation guide; it
installs the repository configuration and key used to verify subsequent Terra
packages. Terra is a third-party repository and can supply other packages too.

BlueBuild includes its CLI in images it builds by default, but the current
Kinoite installation needs a CLI installation to build locally. See the
[CLI installation options](https://github.com/blue-build/cli#installation).
From this repository, run:

```sh
bluebuild build ./recipes/recipe.yml
```

This builds an image locally; it does not switch the running OS. To inspect the
generated Containerfile without building, run `bluebuild generate
./recipes/recipe.yml -o Containerfile`.

Firefox is configured as a system-wide Flathub Flatpak. BlueBuild installs it
on boot, outside the image, when network access is available; a successful image
build alone does not verify that Firefox was installed. Check with `flatpak
list --system --app` after boot.

## Switch an existing Atomic installation

Before switching, back up important data and ensure the image build succeeded.
If Secure Boot is enabled, enroll the BlueBuild kernel module signing key before
the first boot into the NVIDIA image. Follow the current [BlueBuild base image
key enrollment instructions](https://github.com/blue-build/base-images#installation).

After replacing `<github-owner>` with your registry owner, switch first to the
published image without signature enforcement so its signing policy is installed:

```sh
sudo rpm-ostree rebase ostree-unverified-registry:ghcr.io/<github-owner>/my-atomic-os:latest
systemctl reboot
```

Once booted, confirm Umbriel and networking work, then enable image signature
verification and reboot again:

```sh
sudo rpm-ostree rebase ostree-image-signed:docker://ghcr.io/<github-owner>/my-atomic-os:latest
systemctl reboot
```

The image sets greetd defaults under `/usr/etc`. Existing locally modified
`/etc/greetd/config.toml` or display-manager settings can override image defaults;
inspect them if greetd does not start. The image enables Noctalia globally only
for `umbriel-session.target`; existing per-user Noctalia units or compositor
startup commands can override it or cause duplicate instances. Log out and
select Umbriel in the greeter. Umbriel's packaged `Super+Enter` binding launches
kitty; use the launcher for Ghostty or customize the binding in your own Umbriel
configuration. Zsh is installed but does not change the login shell of existing
users; run `chsh -s /bin/zsh` if desired.

Check `nvidia-smi`, `lspci -nnk`, Wi-Fi, audio, Bluetooth and screen sharing after
boot. Secure Boot requires the NVIDIA kernel module signing key to be enrolled;
image signing and kernel-module signing are separate. Fedora retains the prior
OSTree deployment: select it from the boot menu or use `rpm-ostree rollback`
from a working boot if recovery is needed.

User-specific Homebrew and dotfile setup from the reference scripts are not baked
into the system image. Configure them separately in your home directory.

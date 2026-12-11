# Game development container

`ContainerFiles/gamedev` ports the Debian 13 Rider/Godot environment from
`boxkit-dotnet`. It includes Rider, Godot, the
**.NET SDK (LTS)**, **ChatGPT desktop**, and GUI, graphics and audio dependencies.
The installer selects the upstream amd64 or arm64 downloads and checks the
published Rider and Godot checksums. Rider includes its own Java runtime; Godot's `GodotSharp` files stay
alongside its executable for C# support.

Update `RIDER_VERSION` and `GODOT_VERSION` in the Containerfile when upgrading;
they can also be supplied as build arguments.
ChatGPT defaults to latest. It has poor support for downloading previous versions.

The image is deliberately **not included in the GitHub build workflow** yet.
On your host, build it from the repository root and create a Distrobox:

```bash
podman build -f ContainerFiles/gamedev -t localhost/gamedev:latest .
distrobox create --image localhost/gamedev:latest --name gamedev
distrobox enter gamedev
```

Inside the container, export all three desktop launchers and terminal commands:

```bash
/opt/gamedev-export.sh
```

The commands are exported to the host's `~/.local/bin`; ensure that directory is
on your host `PATH`. You can pass another destination to the export script, for
example `/opt/gamedev-export.sh "$HOME/bin"`. Re-run it after recreating the
container. Within the container, `rider`, `godot`, `chatgpt` and `dotnet` are
available directly without exporting.

Before adding the image to CI, check `dotnet --list-sdks`,
`godot --headless --version`, open all three exported applications, and build/run
a C# Godot project. Set Godot's **Dotnet → Editor → External Editor** to
**JetBrains Rider**, using `/usr/local/bin/rider` if an executable path is
needed. Projects targeting older .NET runtimes may need those installed
separately. Godot export templates and platform SDKs are also installed
separately as needed for your game targets.

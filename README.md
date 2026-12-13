# Vibrance.gg

Vibrance.gg is a portable Windows app for desktop color correction while a fullscreen window is active. It includes a configurable status bar, a crosshair editor, a borderless window shortcut and an optional ReShade FX preview.

## Download and run

1. Extract `vibrancegg-release.zip` to a regular folder.
2. Run `Vibrance.exe` from that folder. Keep the other files alongside it.
3. Choose color settings and switch to a borderless fullscreen window. The previous desktop colors return when you switch away, pause effects or close Vibrance.

Requirements are Windows 10 or 11 x64, .NET 8 Desktop Runtime x64 and Microsoft Edge WebView2 Runtime. [.NET 8 downloads](https://dotnet.microsoft.com/en-us/download/dotnet/8.0) · [WebView2 downloads](https://developer.microsoft.com/en-us/microsoft-edge/webview2/#download-section)

Use **Ctrl + Alt + F11** on a windowed game to switch it to borderless fullscreen. Press it again to restore the window. The shortcut is configurable in **Settings → Borderless fullscreen**. In Minecraft Java on GLFW, the shortcut can also take the game out of its native fullscreen mode when the game uses F11 for fullscreen.

The color filter uses the Windows desktop compositor. Visibility in exclusive fullscreen or HDR varies with the display mode. With multiple monitors, the active filter affects the desktop across displays.

## Optional FX preview

From the extracted folder, run these commands in PowerShell:

```powershell
Unblock-File -LiteralPath .\Install-FXRuntime.ps1
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Install-FXRuntime.ps1
```

The script downloads the pinned ReShade 6.8.0 runtime and FX headers, verifies their SHA-256 checksums and places them in the app folder. The FX worker renders on a test image through Direct3D 11. The diagnostics show the GPU time for this preview. Import your own `.fx` files from **.fx preview → Open FX folder**. Certain techniques can also generate a static crosshair overlay. [Official ReShade downloads](https://reshade.me/)

## Build from source

Install the .NET 8 SDK, Visual Studio Build Tools with the **Desktop development with C++** workload and a Windows SDK. Open the **x64 Native Tools Command Prompt** or **Developer PowerShell for Visual Studio** configured for x64, then run in PowerShell from the source root:

```powershell
$deps = Join-Path $env:LOCALAPPDATA 'VibranceGG\BuildDependencies'
Unblock-File -LiteralPath .\Install-FXRuntime.ps1
Unblock-File -LiteralPath .\fx\build.ps1
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Install-FXRuntime.ps1 -BuildDependencies -Dependencies $deps
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\fx\build.ps1 -Dependencies $deps
dotnet publish -c Release --no-self-contained -o .\bin\publish
```

Run `bin\publish\Vibrance.exe`. C# source is in the repository root, the WebView2 interface is in `ui/` and the C++ FX worker is in `fx/native/`. The archive includes the preview assets, including the relative depth and surface normal maps. Building the app does not require the depth estimation model.

## Licensing

Vibrance.gg source code is provided under the MIT license. Third-party components and images are listed separately. [MIT license](LICENSE) · [Third-party notices](THIRD-PARTY.md)

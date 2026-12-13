# Third-party components

- **ReShade 6.8.0** by Patrick Mours and contributors. The optional FX worker uses the ReShade API. The setup script downloads the official x64 runtime and the pinned standard shader headers from their upstream sources. See the BSD 3-Clause notice at `fx/runtime/LICENSE-ReShade.md`. [ReShade 6.8.0 source](https://github.com/crosire/reshade/tree/v6.8.0) · [Shader headers at the pinned revision](https://github.com/crosire/reshade-shaders/tree/fd0022170615ce0d8162d219bff07232fa6dd84f/Shaders)
- **nlohmann/json 3.12.0** by Niels Lohmann. MIT notice at `fx/runtime/LICENSE-JSON.txt`. [Upstream source](https://github.com/nlohmann/json/tree/v3.12.0)
- **Microsoft Edge WebView2 SDK 1.0.4314.35**. Microsoft license and notices are in `licenses/`. The Evergreen runtime is installed separately. [SDK package](https://www.nuget.org/packages/Microsoft.Web.WebView2/1.0.4314.35)
- **Tailwind CSS 3.4**. The compiled stylesheet is included under the MIT license. See `licenses/Tailwind-LICENSE.txt`. [Upstream source](https://github.com/tailwindlabs/tailwindcss/tree/v3.4.17)

## Preview assets

The public release contains perspective crops of these Poly Haven assets under CC0. The color preview, estimated depth and surface normal maps use the same crop. [Poly Haven asset license](https://polyhaven.com/license)

- Industrial courtyard by Grzegorz Wronkowski. [Overcast Industrial Courtyard](https://polyhaven.com/a/overcast_industrial_courtyard)
- Urban alley by Andreas Mischok. [Urban Alley 01](https://polyhaven.com/a/urban_alley_01)
- Abandoned depot by Sergej Majboroda. [Old Depot](https://polyhaven.com/a/old_depot)
- Forest trail by Andreas Mischok. [Forest Slope](https://polyhaven.com/a/forest_slope)

The relative depth maps were estimated with Depth Anything V2 Small. The normal maps were derived from those estimates. The model and its runtime are used for asset preparation and are installed separately from Vibrance.gg. [Depth Anything V2 Small](https://huggingface.co/depth-anything/Depth-Anything-V2-Small-hf)

# Shader bundles for KSP Retooled

This optional build rebuilds `FreeIva.assetbundle` with Vulkan, Direct3D 11 and OpenGL Core. It includes `DepthMask_Culling`, the extinguisher and glass shatter prefabs and the bundle XML. Unity also includes the particle shader through the prefab dependencies.

The released depth-mask shader lacks a Vulkan program, so Unity displays the mask in magenta on that API. In Retooled, the new bundle removed the magenta from the Mk1 Inline Cockpit IVA and the crew portrait.

## Build on Windows

Run this script with the Unity 6000.7.0b11 editor used by KSP Retooled.

```powershell
.\Tools\RetooledShaders\Build-RetooledShaders.ps1 -UnityEditor 'C:\Unity\6000.7.0b11\Editor\Unity.exe' -OutputDirectory 'C:\Temp\RetooledShaders'
```

The script uses a separate Unity project and writes the installation layout under the output directory's `GameData`. With KSP Retooled closed, back up the corresponding existing bundles and copy this layout over its `GameData`.

These bundles target the Unity 6.7 Retooled Player. The stock KSP release continues to use the original Unity project and release bundles.

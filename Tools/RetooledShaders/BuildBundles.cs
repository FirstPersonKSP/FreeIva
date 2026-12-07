using System;
using System.IO;
using UnityEditor;
using UnityEditor.Build;
using UnityEngine;
using UnityEngine.Rendering;

public static class BuildBundles
{
    public static void Run()
    {
        const BuildTarget target = BuildTarget.StandaloneWindows64;
        PlayerSettings.SetUseDefaultGraphicsAPIs(target, false);
        PlayerSettings.SetGraphicsAPIs(target, new[]
        {
            GraphicsDeviceType.Vulkan,
            GraphicsDeviceType.Direct3D11,
            GraphicsDeviceType.OpenGLCore
        });
        PlayerSettings.SetScriptingBackend(NamedBuildTarget.Standalone, ScriptingImplementation.CoreCLR);
        PlayerSettings.colorSpace = ColorSpace.Gamma;
        AssetDatabase.SaveAssets();

        var bundles = new[]
        {
            new AssetBundleBuild
            {
                assetBundleName = "freeiva.assetbundle",
                assetNames = new[]
                {
                    "Assets/ForBundle/DepthMask_Culling.shader",
                    "Assets/ForBundle/extinguisherParticles.prefab",
                    "Assets/ForBundle/glassShatter.prefab",
                    "Assets/XML/freeiva.assetbundle_bundle.xml"
                }
            }
        };

        string output = Path.GetFullPath("../Bundles");
        Directory.CreateDirectory(output);
        var options = BuildAssetBundleOptions.StrictMode | BuildAssetBundleOptions.ChunkBasedCompression
            | BuildAssetBundleOptions.ForceRebuildAssetBundle;
        var manifest = BuildPipeline.BuildAssetBundles(output, bundles, options, target);
        if (manifest == null || manifest.GetAllAssetBundles().Length != bundles.Length)
            throw new InvalidOperationException("The Retooled shader bundle build did not complete.");

        Debug.Log($"RETOOLED_BUNDLES_BUILT {output}");
    }
}

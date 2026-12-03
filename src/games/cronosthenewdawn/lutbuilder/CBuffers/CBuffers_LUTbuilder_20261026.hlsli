cbuffer _RootShaderParameters : register(b0) {
  float4 LUTWeights[2] : packoffset(c005.x);
  float4 ACESMinMaxData : packoffset(c008.x);
  float4 ACESMidData : packoffset(c009.x);
  float4 ACESCoefsLow_0 : packoffset(c010.x);
  float4 ACESCoefsHigh_0 : packoffset(c011.x);
  float ACESCoefsLow_4 : packoffset(c012.x);
  float ACESCoefsHigh_4 : packoffset(c012.y);
  float ACESSceneColorMultiplier : packoffset(c012.z);
  float DisplayVibrance : packoffset(c012.w);
  float DisplaySaturation : packoffset(c013.x);
  float DisplayContrast : packoffset(c013.y);
  float DisplayBlackPoint : packoffset(c013.z);
  float ACESGamutCompression : packoffset(c013.w);
  float4 OverlayColor : packoffset(c014.x);
  float3 ColorScale : packoffset(c015.x);
  float4 ColorSaturation : packoffset(c016.x);
  float4 ColorContrast : packoffset(c017.x);
  float4 ColorGamma : packoffset(c018.x);
  float4 ColorGain : packoffset(c019.x);
  float4 ColorOffset : packoffset(c020.x);
  float4 ColorSaturationShadows : packoffset(c021.x);
  float4 ColorContrastShadows : packoffset(c022.x);
  float4 ColorGammaShadows : packoffset(c023.x);
  float4 ColorGainShadows : packoffset(c024.x);
  float4 ColorOffsetShadows : packoffset(c025.x);
  float4 ColorSaturationMidtones : packoffset(c026.x);
  float4 ColorContrastMidtones : packoffset(c027.x);
  float4 ColorGammaMidtones : packoffset(c028.x);
  float4 ColorGainMidtones : packoffset(c029.x);
  float4 ColorOffsetMidtones : packoffset(c030.x);
  float4 ColorSaturationHighlights : packoffset(c031.x);
  float4 ColorContrastHighlights : packoffset(c032.x);
  float4 ColorGammaHighlights : packoffset(c033.x);
  float4 ColorGainHighlights : packoffset(c034.x);
  float4 ColorOffsetHighlights : packoffset(c035.x);
  float LUTSize : packoffset(c036.x);
  float WhiteTemp : packoffset(c036.y);
  float WhiteTint : packoffset(c036.z);
  float ColorCorrectionShadowsMax : packoffset(c036.w);
  float ColorCorrectionHighlightsMin : packoffset(c037.x);
  float ColorCorrectionHighlightsMax : packoffset(c037.y);
  float BlueCorrection : packoffset(c037.z);
  float ExpandGamut : packoffset(c037.w);
  float ToneCurveAmount : packoffset(c038.x);
  float FilmSlope : packoffset(c038.y);
  float FilmToe : packoffset(c038.z);
  float FilmShoulder : packoffset(c038.w);
  float FilmBlackClip : packoffset(c039.x);
  float FilmWhiteClip : packoffset(c039.y);
  uint bUseMobileTonemapper : packoffset(c039.z);
  uint bIsTemperatureWhiteBalance : packoffset(c039.w);
  float3 MappingPolynomial : packoffset(c040.x);
  float3 InverseGamma : packoffset(c041.x);
  uint OutputDevice : packoffset(c041.w);
  uint OutputGamut : packoffset(c042.x);
  float OutputMaxLuminance : packoffset(c042.y);
  float cb0_042x : packoffset(c043.x);
  float cb0_042y : packoffset(c043.y);
};

static bool is_hdr = (OutputDevice >= 3u) && (OutputGamut <= 6u);

// The October build applies these controls after inverse gamma on the display-referred branch.
void ApplyGameDisplayGrade(inout float r, inout float g, inout float b) {
  float3 color = float3(r, g, b);
  if (DisplayBlackPoint != 0.f) color = max(0.f, color - DisplayBlackPoint);
  if (DisplayContrast != 1.f) color = max(0.f, (color - 0.18f) * DisplayContrast + 0.18f);
  float luma = dot(color, float3(0.2126f, 0.7152f, 0.0722f));
  float3 chroma = (color - luma) * DisplaySaturation;
  color = luma + chroma;
  if (DisplayVibrance != 0.f) {
    float range = max(color.r, max(color.g, color.b)) - min(color.r, min(color.g, color.b));
    color = luma + chroma * (1.f + (1.f - saturate(range) * sign(DisplayVibrance)) * DisplayVibrance);
  }
  r = color.r;
  g = color.g;
  b = color.b;
}

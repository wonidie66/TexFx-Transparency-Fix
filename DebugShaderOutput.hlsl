// Made by Unicornshell, SinsOfSeven

//#define VERTEX_SHADER
//#define PIXEL_SHADER

Texture1D<float4> IniParams : register(t120);
SamplerState sampler0 : register(s0);
Texture2D<float4> ShaderOutput : register(t20);
Texture2D<float4> ShaderOutput1 : register(t21);
Texture2D<float4> ShaderOutput2 : register(t22);
Texture2D<float4> ShaderOutput3 : register(t23);
// Constant flags

// 1/width, 1/height, width, height
#define RT_SIZE IniParams[0].xy
#define FLIP IniParams[0].zw
#define OVERLAY_BLEND IniParams[1].x
#define OVERLAY_NON_ZERO IniParams[1].y
#define PASS IniParams[70].x
#define V18_SRGB_FIX IniParams[70].y


#ifdef VERTEX_SHADER

void main(
    uint vid : SV_VertexID,
    out float4 pos : SV_POSITION,
    out float2 uv  : TEXCOORD0)
{
    // Fullscreen triangle
    float2 positions[3] = {
        float2(-1.0, -1.0),
        float2(-1.0,  3.0),
        float2( 3.0, -1.0)
    };

    float2 uvs[3] = {
        float2(0.0, 1.0),
        float2(0.0, -1.0),
        float2(2.0, 1.0)
    };

    pos = float4(positions[vid], 0.5, 1.0);
    uv  = uvs[vid];
}

#endif


#ifdef PIXEL_SHADER

// V18-only correction:
// ShaderOutput is sampled from an sRGB view (hardware decodes to linear),
// while the V18 scene RT is R8G8B8A8_UNORM (no automatic sRGB encoding).
// y70 == 18 enables linear-to-sRGB encoding only for the V18 composite.
float3 LinearToSRGB(float3 linearColor)
{
    linearColor = max(linearColor, 0.0f);
    float3 low  = 12.92f * linearColor;
    float3 high = 1.055f * pow(linearColor, 1.0f / 2.4f) - 0.055f;
    return lerp(low, high, step(0.0031308f, linearColor));
}

void main(float4 svpos : SV_POSITION,
                    float2 uv : TEXCOORD0,
                    out float4 target : SV_Target0) {

    if (FLIP.x) uv.x = 1.0 - uv.x;
    if (FLIP.y) uv.y = 1.0 - uv.y;

    float4 color = ShaderOutput.Sample(sampler0, uv).xyzw;

    // Keep the original alpha/depth/mask logic unchanged.
    // Encode RGB only when the V18 scene-RT path explicitly enables y70.
    if (V18_SRGB_FIX > 17.5f && V18_SRGB_FIX < 18.5f) {
        color.rgb = LinearToSRGB(color.rgb);
    }
    float4 rt6 = ShaderOutput1.Sample(sampler0, uv).xyzw;
    float4 depth = ShaderOutput2.Sample(sampler0, uv).xyzw;
    float4 depth1 = ShaderOutput3.Sample(sampler0, uv).xyzw;
    // I want to experiment with using a loop here,
    // rather than using 2 executions of the shader.
    float x = (depth.x >= depth1.x) ? 1 : (rt6.w);
    if (rt6.w == 1.0) {discard;}
    if (rt6.w == 0.0) {discard;}

    target.xyzw = float4(color.xyz, (1-x));
    if (PASS == 1.0f) {
        if (rt6.g > 0) {discard;}
    } else {
        if (rt6.g < 0) {discard;}
    }
    return;
}


#endif

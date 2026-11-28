#include <metal_stdlib>
using namespace metal;

struct RippleVertex {
    float4 position [[position]];
    float2 uv;
};

vertex RippleVertex rippleVertex(uint index [[vertex_id]]) {
    float2 uv = float2((index << 1) & 2, index & 2);
    return { float4(uv.x * 2.0 - 1.0, 1.0 - uv.y * 2.0, 0.0, 1.0), uv };
}

static float gaussian(float x) { return exp(-x * x); }

fragment float4 rippleFragment(RippleVertex input [[stage_in]],
                               constant float4& frame [[buffer(0)]]) {
    float t = frame.z;
    if (t <= 0.0 || t >= 1.0) return 0.0;

    float2 p = input.uv * frame.xy;
    float start = min(44.0, frame.y * 0.16);
    float travel = mix(t, smoothstep(0.0, 1.0, t), 0.25);
    float tip = mix(start, frame.y + 30.0, travel);
    float x = p.x - frame.x * 0.5 - 3.5 * sin((p.y - start) * 0.018);
    float behind = tip - p.y;
    float age = max(0.0, behind);
    float reach = min(130.0, frame.x * 0.31);

    // Each point on the stroke releases a short packet sideways after the tip passes.
    float side = sqrt(x * x + 9.0);
    float outward = reach * (1.0 - exp(-age / 92.0));
    float local = side - outward;
    float packet = gaussian(local / (9.0 + 0.29 * outward));
    float grain = sin(0.061 * x + 0.039 * p.y) + 0.65 * sin(0.033 * x - 0.083 * p.y);
    float phase = local * 0.16 + 1.7 * grain;
    float facets = 0.24 + 0.76 * gaussian(sin(p.y * 0.078 + x * 0.032) * 1.65);
    float wake = facets * packet * (cos(phase) + 0.22 * cos(2.0 * phase + 0.4))
               * smoothstep(1.0, 27.0, behind) * exp(-age / 78.0);
    float contact = -gaussian(x / 10.0) * gaussian(behind / 17.0);
    float startMask = smoothstep(start - 16.0, start + 12.0, p.y);
    float depthFade = mix(1.0, 0.18, smoothstep(start, frame.y, p.y));
    float height = (4.6 * contact + 4.2 * wake) * startMask;

    // Broken reflections pick out facets of the wake and leave clear water between them.
    float2 slope = float2(dfdx(height), dfdy(height));
    float illumination = dot(slope, float2(-0.82, -0.57));
    float skyPatch = smoothstep(-1.6, 1.5, grain);
    float light = smoothstep(0.01, 0.63, illumination) * mix(0.36, 0.82, skyPatch);
    float shade = smoothstep(0.01, 0.63, -illumination) * mix(0.18, 0.42, skyPatch);
    float visibility = smoothstep(0.0, 0.09, t) * (1.0 - smoothstep(0.81, 1.0, t));
    float3 sky = float3(0.99, 1.0, 0.95);
    float3 lake = float3(0.26, 0.51, 0.39);
    return visibility * depthFade * float4(sky * light + lake * shade, light + shade);
}

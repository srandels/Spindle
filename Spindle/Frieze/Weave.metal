#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// One ripple, as if the cloth were pressed and let go: low folds that travel
// outward from the finger and die away with distance. Returns how far to push
// the sampling point (x, y) and how the light falls on the fold (z). `reach`
// grows as the ripple spreads.
static float3 ripple(float2 position, float2 centre, float strength, float reach, float time) {
    if (strength <= 0.0 || reach <= 1.0) { return float3(0.0); }
    float2 away = position - centre;
    float d = length(away);
    if (d >= reach) { return float3(0.0); }
    float fall = 1.0 - d / reach;
    // Nothing moves at the very centre, so the folds have no seam there.
    // Strongest just beyond the fingertip, where it can be seen.
    float envelope = fall * sqrt(fall) * smoothstep(0.0, 34.0, d) * strength;
    float phase = d * 0.12 - time * 5.0;
    float2 push = (away / max(d, 0.001)) * sin(phase) * 6.0 * envelope;
    return float3(push, cos(phase) * envelope);
}

// A layer effect for the cloth: a faint sheen on every thread, and ripples
// under fingers. `origin` is where the thread grid starts, so the sheen stays
// on the threads as the cloth moves. Each finger is (x, y, strength, reach).
[[ stitchable ]] half4 weave(float2 position, SwiftUI::Layer layer, float threadSize, float2 origin, float time,
                             float4 f0, float4 f1, float4 f2, float4 f3) {
    float3 fold = ripple(position, f0.xy, f0.z, f0.w, time) + ripple(position, f1.xy, f1.z, f1.w, time)
                + ripple(position, f2.xy, f2.z, f2.w, time) + ripple(position, f3.xy, f3.z, f3.w, time);
    float2 at = position + clamp(fold.xy, -10.0, 10.0);
    half4 colour = layer.sample(at);
    float size = max(threadSize, 0.5);
    float2 cell = fract((at - origin) / size);
    // Lighter toward the top left of each thread, darker toward the bottom right: at most 6%.
    float sheen = (1.0 - cell.x - cell.y) * 0.06;
    // The folds catch the light a little.
    float light = clamp(fold.z, -1.0, 1.0) * 0.22;
    colour.rgb *= half(1.0 + sheen + light);
    return colour;
}

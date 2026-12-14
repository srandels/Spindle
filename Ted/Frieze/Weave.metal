#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// One ripple: pushes the sampling point outward and back in a ring that
// travels away from the finger and fades with distance.
static float2 ripple(float2 position, float2 centre, float strength, float time) {
    if (strength <= 0.0) { return float2(0.0); }
    float2 away = position - centre;
    float d = length(away);
    if (d >= 60.0 || d < 0.001) { return float2(0.0); }
    float fall = 1.0 - d / 60.0;
    return (away / d) * sin(d * 0.32 - time * 7.0) * 2.0 * fall * fall * strength;
}

// A layer effect for the cloth: a faint sheen on every thread, and ripples
// under fingers. `origin` is where the thread grid starts, so the sheen stays
// on the threads as the cloth moves.
[[ stitchable ]] half4 weave(float2 position, SwiftUI::Layer layer, float threadSize, float2 origin, float time,
                             float2 p0, float s0, float2 p1, float s1, float2 p2, float s2, float2 p3, float s3) {
    float2 at = position;
    at += ripple(position, p0, s0, time);
    at += ripple(position, p1, s1, time);
    at += ripple(position, p2, s2, time);
    at += ripple(position, p3, s3, time);
    half4 colour = layer.sample(at);
    float size = max(threadSize, 0.5);
    float2 cell = fract((at - origin) / size);
    // Lighter toward the top left of each thread, darker toward the bottom right: at most 6%.
    float sheen = (1.0 - cell.x - cell.y) * 0.06;
    colour.rgb *= half(1.0 + sheen);
    return colour;
}

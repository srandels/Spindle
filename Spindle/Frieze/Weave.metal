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

// How far the breathing cloth moves at `position`: a low billow, held along all
// four edges of the view and passing slowly down it. It only ever pulls from
// nearer the middle or lets go again by less than the distance to the edge, so
// nothing from outside the cloth is ever drawn in. Never longer than `swell`.
static float2 breath(float2 position, float2 size, float swell, float phase) {
    float2 along = position / max(size, 1.0);
    float2 held = sin(along * 2.0 * M_PI_F);
    float when = phase - along.y * 1.8 - along.x * 0.5;
    return held * float2(sin(when), sin(when - 0.6)) * swell * 0.7;
}

// How much of a band `width` wide, about the gap after each thread, falls in
// this pixel, across and along: 0 none, 1 all of it. Everything is in threads,
// and no band is wider than `most`. Measured over the whole pixel rather than
// at its middle, since a thread is only a few pixels wide and seldom a whole
// number of them; otherwise the gaps would beat against the screen.
static float2 gaps(float2 cell, float pixel, float width, float most) {
    float reach = min(width, most) * 0.5;
    // From the middle of the pixel to the middle of the nearest gap, which is
    // the last pixel of a thread's place.
    float2 away = abs(fract(cell + min(pixel, 0.25) * 0.5 + 0.5) - 0.5);
    float2 covered = min(away + pixel * 0.5, reach) - max(away - pixel * 0.5, -reach);
    return clamp(covered / pixel, 0.0, 1.0);
}

// A layer effect for the cloth: a faint sheen on every thread, ripples under
// fingers, a slow breath, and candlelight from behind. `origin` is where the
// thread grid starts, so the sheen stays on the threads as the cloth moves.
// `cloth` is the woven part of the view (left, top, right, bottom) and `life`
// is (light, swell, phase). Each finger is (x, y, strength, reach).
[[ stitchable ]] half4 weave(float2 position, SwiftUI::Layer layer, float4 bounds, float threadSize, float2 origin, float time,
                             float scale, float4 cloth, float3 life, float4 f0, float4 f1, float4 f2, float4 f3) {
    float3 fold = ripple(position, f0.xy, f0.z, f0.w, time) + ripple(position, f1.xy, f1.z, f1.w, time)
                + ripple(position, f2.xy, f2.z, f2.w, time) + ripple(position, f3.xy, f3.z, f3.w, time);
    float2 at = position + clamp(fold.xy, -10.0, 10.0) + breath(position, bounds.zw, life.y, life.z);
    half4 colour = layer.sample(at);
    float size = max(threadSize, 0.5);
    float2 cell = fract((at - origin) / size);
    // Lighter toward the top left of each thread, darker toward the bottom right: at most 6%.
    float sheen = (1.0 - cell.x - cell.y) * 0.06;
    // The folds catch the light a little.
    float light = clamp(fold.z, -1.0, 1.0) * 0.22;
    colour.rgb *= half(1.0 + sheen + light);

    if (life.x > 0.0) {
        // Through the cloth it comes between the threads, and a little of it
        // round their edges; the middle of a thread stops it. Beside the cloth
        // and beyond its edge there is nothing in its way but what is drawn
        // there: warp, weights, the spindle.
        float pixel = 1.0 / max(size * scale, 1.0);
        float2 gap = gaps(cell, pixel, pixel, 0.25);
        float2 edges = gaps(cell, pixel, pixel * 2.4, 0.5);
        float through = 0.65 * (gap.x + gap.y - gap.x * gap.y) + 0.35 * (edges.x + edges.y - edges.x * edges.y);
        float bare = 0.6 * (1.0 - smoothstep(0.08, 0.25, float(max(colour.r, max(colour.g, colour.b)))));
        bool woven = all(at >= cloth.xy) && all(at < cloth.zw);
        // The candle stands a little below the middle.
        float2 from = (position - bounds.zw * float2(0.5, 0.58)) / max(bounds.z, bounds.w);
        float near = exp(-dot(from, from) * 5.0);
        float candle = life.x * near * (woven ? through : bare) * 0.06;
        // Less of it on a pale thread than a dark one, so linen and paper never glare.
        colour.rgb += half3(1.0, 0.706, 0.369) * half(candle) * (1.0h - 0.5h * colour.rgb);
    }
    return colour;
}

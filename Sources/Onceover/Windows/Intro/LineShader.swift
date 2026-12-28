/// The Metal code of the 3D mark, from design/mock/intro.js. It is compiled when the intro starts, because the Command Line Tools cannot build .metal files.
enum LineShader {
    static let middleRings = 220, capRings = 9, sides = 28
    static let rings = middleRings + capRings * 2

    static let source = """
    #include <metal_stdlib>
    using namespace metal;

    constant int MIDDLE = \(middleRings), CAP = \(capRings), SIDES = \(sides), RINGS = \(rings);
    constant float RADIUS = 0.148, LENGTH = 9.0;

    struct Frame {
        float4x4 projection;
        float4x4 view;      // turn, then move away from the camera
        float tail, head;   // the part of the line that is drawn, 0 to 1
        float wave;         // phase of the slow wave along the line
        float flow;         // where the pulse of light is
        uint last;          // index of the last point
    };

    struct Tube {
        float4 position [[position]];
        float along;
        float3 normal, toEye;
    };

    static float3 at(constant packed_float3 *points, uint last, float u) {
        float f = clamp(u, 0.0, 1.0) * last;
        uint i = min(uint(f), last - 1);
        return mix(float3(points[i]), float3(points[i + 1]), f - i);
    }

    // One ring of the tube for each place on the line. The first and last rings close it with round ends.
    vertex Tube tubeVertex(uint id [[vertex_id]], constant packed_float3 *points [[buffer(0)]], constant Frame &frame [[buffer(1)]]) {
        int ring = id / (SIDES + 1), side = id % (SIDES + 1);
        float cap = RADIUS / LENGTH, span = max(frame.head - frame.tail, cap * 2.02);
        float u, size = 1, lean = 0;
        if (ring < CAP) {
            float a = float(ring) / CAP * M_PI_2_F;
            u = frame.tail + cap * (1 - cos(a)); size = sin(a); lean = -cos(a);
        } else if (ring >= CAP + MIDDLE) {
            float a = float(RINGS - 1 - ring) / CAP * M_PI_2_F;
            u = frame.tail + span - cap * (1 - cos(a)); size = sin(a); lean = cos(a);
        } else {
            u = frame.tail + cap + (span - 2 * cap) * float(ring - CAP) / (MIDDLE - 1);
        }
        float3 center = at(points, frame.last, u);
        float3 forward = normalize(at(points, frame.last, u + 0.004) - at(points, frame.last, u - 0.004));
        float3 across = normalize(float3(forward.y, -forward.x, 0));
        float3 up = cross(forward, across);
        float angle = float(side) / SIDES * 2 * M_PI_F;
        float3 out = across * cos(angle) + up * sin(angle);
        center.y += sin(frame.wave - u * 5) * 0.03;

        float4 place = frame.view * float4(center + out * RADIUS * size, 1);
        Tube tube;
        tube.position = frame.projection * place;
        tube.along = u;
        tube.normal = (frame.view * float4(out * size + forward * lean, 0)).xyz;
        tube.toEye = -place.xyz;
        return tube;
    }

    static float3 tint(float x) {
        float3 coral = float3(1.0, 0.50, 0.39), white = float3(1.0, 0.97, 0.95), mint = float3(0.45, 0.93, 0.72);
        return x < 0.46 ? mix(coral, white, smoothstep(0.0, 0.46, x)) : mix(white, mint, smoothstep(0.46, 1.0, x));
    }

    fragment float4 tubeFragment(Tube tube [[stage_in]], constant Frame &frame [[buffer(1)]]) {
        float3 n = normalize(tube.normal), v = normalize(tube.toEye);
        float facing = clamp(dot(n, v), 0.0, 1.0), edge = pow(1 - facing, 2.4);
        float3 color = tint(tube.along);
        // A bright core: it gives light, so it has no shadow side.
        float3 light = mix(color, float3(1), 0.42 * pow(facing, 3.0));
        // A richer color at the rim keeps the line clear where it crosses itself.
        light = mix(light, color * mix(float3(1), color, 0.8) * 0.80, edge * 0.9);
        light += 0.10 * pow(max(dot(n, normalize(float3(-0.3, 0.85, 0.5))), 0.0), 6.0);
        float w = tube.along - frame.flow;
        light += 0.30 * color * exp(-w * w * 60);
        return float4(min(light, 1.0), 1);
    }

    struct Sheet { float4 position [[position]]; float2 uv; };

    vertex Sheet sheetVertex(uint id [[vertex_id]]) {
        float2 uv = float2((id << 1) & 2, id & 2);
        return { float4(uv.x * 2 - 1, 1 - uv.y * 2, 1, 1), uv };
    }

    // The soft light around the line: its blurred shape in one warm color.
    fragment float4 glowFragment(Sheet sheet [[stage_in]], texture2d<float> blurred [[texture(0)]]) {
        constexpr sampler smooth(filter::linear, address::clamp_to_zero);
        float a = blurred.sample(smooth, sheet.uv).a * 0.36;
        return float4(float3(1.0, 0.902, 0.867) * a, a);
    }
    """
}

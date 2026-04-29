const std = @import("std");
const niche = @import("niche");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();
    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    if (args.len > 1 and (std.mem.eql(u8, args[1], "--help") or std.mem.eql(u8, args[1], "-h"))) {
        try printHelp();
        return;
    }
    if (args.len > 1 and std.mem.eql(u8, args[1], "--sample")) {
        try printJson(std.io.getStdOut().writer(), niche.analyze(niche.sampleProfile()));
        return;
    }
    if (args.len > 1 and std.mem.eql(u8, args[1], "--serve")) {
        const port: u16 = if (args.len > 2) try std.fmt.parseInt(u16, args[2], 10) else 8080;
        try serve(port);
        return;
    }
    try printHelp();
}

fn printHelp() !void {
    const out = std.io.getStdOut().writer();
    try out.writeAll(
        \\Niche — niche construction ecology for career role design
        \\
        \\Usage:
        \\  niche --serve [port]   Start the local web app
        \\  niche --sample         Print sample role-habitat analysis as JSON
        \\  niche --help           Show this help
        \\
        \\The web app is local-first and deterministic: it models selection pressures,
        \\affordance gaps, niche breadth, keystone interventions, and manager briefs.
        \\
    );
}

fn serve(port: u16) !void {
    const address = try std.net.Address.parseIp("127.0.0.1", port);
    var server = try address.listen(.{ .reuse_address = true });
    defer server.deinit();
    std.debug.print("Niche web app listening on http://127.0.0.1:{d}\n", .{port});

    while (true) {
        var connection = try server.accept();
        defer connection.stream.close();
        var buffer: [8192]u8 = undefined;
        const n = try connection.stream.read(&buffer);
        const request = buffer[0..n];
        if (std.mem.startsWith(u8, request, "GET /api/sample") or std.mem.startsWith(u8, request, "POST /api/analyze")) {
            var body_buf: [4096]u8 = undefined;
            var stream = std.io.fixedBufferStream(&body_buf);
            try printJson(stream.writer(), niche.analyze(niche.sampleProfile()));
            try respond(connection.stream.writer(), "application/json", stream.getWritten());
        } else if (std.mem.startsWith(u8, request, "GET /health")) {
            try respond(connection.stream.writer(), "application/json", "{\"ok\":true,\"app\":\"niche\"}\n");
        } else {
            try respond(connection.stream.writer(), "text/html; charset=utf-8", index_html);
        }
    }
}

fn respond(writer: anytype, content_type: []const u8, body: []const u8) !void {
    try writer.print("HTTP/1.1 200 OK\r\nContent-Type: {s}\r\nContent-Length: {d}\r\nConnection: close\r\n\r\n", .{ content_type, body.len });
    try writer.writeAll(body);
}

fn printJson(writer: anytype, a: niche.Analysis) !void {
    try writer.writeAll("{\n");
    try writer.print("  \"pressure_index\": {d:.3},\n", .{a.pressure_index});
    try writer.print("  \"niche_breadth\": {d:.3},\n", .{a.niche_breadth});
    try writer.print("  \"invisibility_index\": {d:.3},\n", .{a.invisibility_index});
    try writer.print("  \"interruption_load\": {d:.3},\n", .{a.interruption_load});
    try writer.print("  \"resilience\": {d:.3},\n", .{a.resilience});
    try writer.print("  \"primary_pressure\": \"{s}\",\n", .{a.primary_pressure.label});
    try writer.print("  \"pressure_explanation\": \"{s}\",\n", .{a.primary_pressure.explanation});
    try writer.print("  \"affordance_gap\": \"{s}\",\n", .{a.affordance_gap});
    try writer.print("  \"top_intervention\": \"{s}\",\n", .{a.top_intervention.name});
    try writer.print("  \"intervention_score\": {d:.3},\n", .{a.top_intervention.score});
    try writer.print("  \"intervention_risk\": \"{s}\",\n", .{a.top_intervention.risk});
    try writer.print("  \"feedback_window\": \"{s}\",\n", .{a.top_intervention.feedback});
    try writer.print("  \"inheritance_plan\": \"{s}\",\n", .{a.inheritance_plan});
    try writer.print("  \"manager_brief\": \"{s}\"\n", .{a.manager_brief});
    try writer.writeAll("}\n");
}

const index_html =
    \\<!doctype html>
    \\<html lang="en">
    \\<head>
    \\<meta charset="utf-8" />
    \\<meta name="viewport" content="width=device-width, initial-scale=1" />
    \\<title>Niche — Career Role Habitat Mapper</title>
    \\<style>
    \\body{margin:0;font-family:Inter,system-ui,sans-serif;background:#101814;color:#edf7ef}main{max-width:1100px;margin:auto;padding:32px}h1{font-size:48px;margin:0 0 8px}.grid{display:grid;grid-template-columns:1fr 1fr;gap:20px}.card{background:#17251d;border:1px solid #2d4c38;border-radius:18px;padding:20px;box-shadow:0 20px 50px #0006}.score{font-size:44px;font-weight:800;color:#a8ffb5}.bar{height:14px;background:#26372b;border-radius:99px;overflow:hidden}.fill{height:100%;background:linear-gradient(90deg,#6ee7b7,#facc15)}button{background:#a8ffb5;color:#102015;border:0;border-radius:12px;padding:12px 16px;font-weight:800;cursor:pointer}textarea{width:100%;height:110px;border-radius:12px;background:#0d1410;color:#e5ffe9;border:1px solid #395944;padding:12px}svg{width:100%;height:260px;background:#0d1410;border-radius:14px}.muted{color:#b8c7ba}@media(max-width:800px){.grid{grid-template-columns:1fr}h1{font-size:36px}}
    \\</style>
    \\</head>
    \\<body><main>
    \\<p class="muted">Niche construction ecology → private career role design</p>
    \\<h1>Map your work habitat. Redesign the selection pressures.</h1>
    \\<p>Instead of blaming yourself for friction, Niche asks which local environmental change would make your best behavior easier, safer, and more visible.</p>
    \\<div class="grid">
    \\<section class="card"><h2>Role habitat notes</h2><textarea id="notes">Urgent escalations are visible and rewarded. Preventive documentation, mentoring, and handoff cleanup matter but disappear from recognition.</textarea><p><button onclick="analyze()">Run niche analysis</button></p><p class="muted">This demo uses deterministic Zig scoring. No data leaves this local process.</p></section>
    \\<section class="card"><h2>Selection pressure</h2><div class="score" id="pressure">—</div><div class="bar"><div class="fill" id="pressureBar" style="width:0%"></div></div><p id="pressureText"></p></section>
    \\<section class="card"><h2>Adaptive landscape</h2><svg viewBox="0 0 500 260" id="map"><path d="M20 215 C90 120 130 235 210 135 C280 45 340 195 480 70" fill="none" stroke="#6ee7b7" stroke-width="8"/><circle cx="105" cy="170" r="15" fill="#f87171"/><circle cx="292" cy="96" r="15" fill="#facc15"/><circle cx="420" cy="98" r="15" fill="#a8ffb5"/><text x="75" y="205" fill="#edf7ef">current trap</text><text x="250" y="75" fill="#edf7ef">experiment</text><text x="380" y="130" fill="#edf7ef">inherited norm</text></svg></section>
    \\<section class="card"><h2>Keystone experiment</h2><h3 id="intervention">—</h3><p id="gap"></p><p><b>Manager brief:</b> <span id="brief"></span></p></section>
    \\</div>
    \\</main><script>
    \\async function analyze(){const r=await fetch('/api/sample');const d=await r.json();document.getElementById('pressure').textContent=Math.round(d.pressure_index*100)+'%';document.getElementById('pressureBar').style.width=Math.round(d.pressure_index*100)+'%';document.getElementById('pressureText').textContent=d.primary_pressure+': '+d.pressure_explanation;document.getElementById('intervention').textContent=d.top_intervention+' ('+d.intervention_risk+' risk, '+d.feedback_window+')';document.getElementById('gap').textContent=d.affordance_gap+' '+d.inheritance_plan;document.getElementById('brief').textContent=d.manager_brief}analyze();
    \\</script></body></html>
;

test "sample JSON can be rendered" {
    var buf: [4096]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);
    try printJson(stream.writer(), niche.analyze(niche.sampleProfile()));
    const out = stream.getWritten();
    try std.testing.expect(std.mem.indexOf(u8, out, "pressure_index") != null);
    try std.testing.expect(std.mem.indexOf(u8, out, "visible prevention ledger") != null);
}

test "html contains web app hooks" {
    try std.testing.expect(std.mem.indexOf(u8, index_html, "Run niche analysis") != null);
    try std.testing.expect(std.mem.indexOf(u8, index_html, "/api/sample") != null);
}

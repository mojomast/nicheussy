const std = @import("std");
const niche = @import("niche");

test "sample role produces actionable intervention" {
    const analysis = niche.analyze(niche.sampleProfile());
    try std.testing.expect(analysis.pressure_index > 0.4);
    try std.testing.expect(std.mem.eql(u8, analysis.top_intervention.name, "visible prevention ledger"));
}

test "manager brief is non blaming" {
    const analysis = niche.analyze(niche.sampleProfile());
    try std.testing.expect(std.mem.indexOf(u8, analysis.manager_brief, "not asking for special treatment") != null);
}

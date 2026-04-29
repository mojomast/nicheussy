const std = @import("std");

pub const Task = struct {
    name: []const u8,
    energy: u8, // 0 draining, 10 energizing
    visibility: u8, // 0 invisible, 10 widely noticed
    interruptions: u8, // 0 calm, 10 constantly interrupted
    reward: u8, // 0 unrewarded, 10 strongly rewarded
    importance: u8, // 0 trivial, 10 mission critical
};

pub const Stakeholder = struct {
    name: []const u8,
    influence: u8,
    support: u8,
    dependency: u8,
};

pub const Intervention = struct {
    name: []const u8,
    leverage: u8,
    reversibility: u8,
    safety: u8,
    persistence: u8,
    feedback_days: u8,
};

pub const RoleProfile = struct {
    title: []const u8,
    tasks: []const Task,
    stakeholders: []const Stakeholder,
    interventions: []const Intervention,
    manager_support: u8,
    authority: u8,
};

pub const Pressure = struct {
    label: []const u8,
    score: f64,
    explanation: []const u8,
};

pub const RankedIntervention = struct {
    name: []const u8,
    score: f64,
    risk: []const u8,
    feedback: []const u8,
};

pub const Analysis = struct {
    pressure_index: f64,
    niche_breadth: f64,
    invisibility_index: f64,
    interruption_load: f64,
    resilience: f64,
    primary_pressure: Pressure,
    affordance_gap: []const u8,
    inheritance_plan: []const u8,
    manager_brief: []const u8,
    top_intervention: RankedIntervention,
};

fn clamp01(x: f64) f64 {
    if (x < 0) return 0;
    if (x > 1) return 1;
    return x;
}

fn avgTask(comptime field: enum { energy, visibility, interruptions, reward, importance }, tasks: []const Task) f64 {
    if (tasks.len == 0) return 0;
    var total: f64 = 0;
    for (tasks) |t| {
        total += @floatFromInt(switch (field) {
            .energy => t.energy,
            .visibility => t.visibility,
            .interruptions => t.interruptions,
            .reward => t.reward,
            .importance => t.importance,
        });
    }
    return total / @as(f64, @floatFromInt(tasks.len));
}

pub fn selectionPressure(profile: RoleProfile) f64 {
    const interruption = avgTask(.interruptions, profile.tasks) / 10.0;
    const invisibility = 1.0 - avgTask(.visibility, profile.tasks) / 10.0;
    const unrewarded = 1.0 - avgTask(.reward, profile.tasks) / 10.0;
    const low_energy = 1.0 - avgTask(.energy, profile.tasks) / 10.0;
    const low_authority = 1.0 - @as(f64, @floatFromInt(profile.authority)) / 10.0;
    return clamp01(interruption * 0.28 + invisibility * 0.25 + unrewarded * 0.20 + low_energy * 0.17 + low_authority * 0.10);
}

pub fn nicheBreadth(profile: RoleProfile) f64 {
    if (profile.tasks.len == 0) return 0;
    var viable: f64 = 0;
    var brittle_penalty: f64 = 0;
    for (profile.tasks) |t| {
        if (t.energy >= 5 and t.importance >= 5) viable += 1;
        if (t.importance >= 8 and (t.visibility <= 3 or t.interruptions >= 8)) brittle_penalty += 0.12;
    }
    const breadth = viable / @as(f64, @floatFromInt(profile.tasks.len));
    const stakeholder_penalty = singleStakeholderRisk(profile) * 0.20;
    return clamp01(breadth - brittle_penalty - stakeholder_penalty);
}

pub fn singleStakeholderRisk(profile: RoleProfile) f64 {
    if (profile.stakeholders.len == 0) return 0.5;
    var max_dep: f64 = 0;
    var total: f64 = 0;
    for (profile.stakeholders) |s| {
        const dep: f64 = @floatFromInt(s.dependency * s.influence);
        total += dep;
        if (dep > max_dep) max_dep = dep;
    }
    if (total == 0) return 0;
    return max_dep / total;
}

pub fn rankIntervention(profile: RoleProfile, i: Intervention) RankedIntervention {
    const leverage: f64 = @floatFromInt(i.leverage);
    const reversible: f64 = @floatFromInt(i.reversibility);
    const safety: f64 = @floatFromInt(i.safety);
    const persistence: f64 = @floatFromInt(i.persistence);
    const support = (@as(f64, @floatFromInt(profile.manager_support)) + @as(f64, @floatFromInt(profile.authority))) / 20.0;
    const speed_bonus: f64 = if (i.feedback_days <= 7) 1.10 else if (i.feedback_days <= 14) 1.0 else 0.88;
    const score = ((leverage * 0.36 + reversible * 0.22 + safety * 0.24 + persistence * 0.18) / 10.0) * (0.75 + support * 0.25) * speed_bonus;
    return .{
        .name = i.name,
        .score = clamp01(score),
        .risk = if (i.safety >= 8 and i.reversibility >= 7) "low" else if (i.safety >= 5) "medium" else "high",
        .feedback = if (i.feedback_days <= 7) "one-week experiment" else if (i.feedback_days <= 21) "two-to-three week experiment" else "slow feedback loop",
    };
}

pub fn bestIntervention(profile: RoleProfile) RankedIntervention {
    var best = RankedIntervention{ .name = "document hidden work", .score = 0, .risk = "low", .feedback = "one-week experiment" };
    for (profile.interventions) |i| {
        const r = rankIntervention(profile, i);
        if (r.score > best.score) best = r;
    }
    return best;
}

pub fn analyze(profile: RoleProfile) Analysis {
    const pressure = selectionPressure(profile);
    const breadth = nicheBreadth(profile);
    const invis = 1.0 - avgTask(.visibility, profile.tasks) / 10.0;
    const interrupt = avgTask(.interruptions, profile.tasks) / 10.0;
    const resilience = clamp01((breadth * 0.45) + ((1.0 - pressure) * 0.35) + (@as(f64, @floatFromInt(profile.manager_support)) / 10.0 * 0.20));
    const primary = if (invis >= interrupt and invis >= 0.45)
        Pressure{ .label = "Invisible maintenance pressure", .score = invis, .explanation = "Important preventive work is not seen or rewarded, so the role selects for visible rescue instead." }
    else if (interrupt >= 0.45)
        Pressure{ .label = "Interruption habitat pressure", .score = interrupt, .explanation = "The local work habitat fragments attention and makes thoughtful work unnecessarily costly." }
    else
        Pressure{ .label = "Narrow niche pressure", .score = 1.0 - breadth, .explanation = "The role depends on too few viable tasks, stakeholders, or feedback channels." };
    const gap = if (invis >= 0.45) "Make quiet prevention legible with a lightweight queue, dashboard, or weekly evidence note."
        else if (interrupt >= 0.45) "Create an intake boundary or office-hour ritual so requests stop arriving as random habitat shocks."
        else "Widen the role niche by adding one energizing task and one new recognition path.";
    const inherit = "Turn the chosen experiment into ecological inheritance: a shared template, recurring ritual, visible board, or stakeholder expectation that persists without heroic effort.";
    const brief = "I am not asking for special treatment; I want to adjust the environment so valuable work becomes easier to do and easier to see. Can we run a small reversible experiment and review the signals next week?";
    return .{
        .pressure_index = pressure,
        .niche_breadth = breadth,
        .invisibility_index = invis,
        .interruption_load = interrupt,
        .resilience = resilience,
        .primary_pressure = primary,
        .affordance_gap = gap,
        .inheritance_plan = inherit,
        .manager_brief = brief,
        .top_intervention = bestIntervention(profile),
    };
}

pub fn sampleProfile() RoleProfile {
    const tasks = [_]Task{
        .{ .name = "urgent escalations", .energy = 3, .visibility = 9, .interruptions = 9, .reward = 8, .importance = 8 },
        .{ .name = "preventive documentation", .energy = 8, .visibility = 2, .interruptions = 4, .reward = 3, .importance = 9 },
        .{ .name = "stakeholder handoffs", .energy = 6, .visibility = 4, .interruptions = 6, .reward = 5, .importance = 7 },
        .{ .name = "mentoring juniors", .energy = 9, .visibility = 3, .interruptions = 3, .reward = 4, .importance = 6 },
    };
    const stakeholders = [_]Stakeholder{
        .{ .name = "manager", .influence = 9, .support = 7, .dependency = 8 },
        .{ .name = "support queue", .influence = 7, .support = 4, .dependency = 9 },
        .{ .name = "peer team", .influence = 5, .support = 6, .dependency = 5 },
    };
    const interventions = [_]Intervention{
        .{ .name = "visible prevention ledger", .leverage = 8, .reversibility = 9, .safety = 9, .persistence = 7, .feedback_days = 7 },
        .{ .name = "two-hour request intake boundary", .leverage = 7, .reversibility = 8, .safety = 7, .persistence = 8, .feedback_days = 7 },
        .{ .name = "rotate escalation owner", .leverage = 9, .reversibility = 5, .safety = 5, .persistence = 6, .feedback_days = 14 },
    };
    return .{ .title = "Support engineer with invisible prevention work", .tasks = &tasks, .stakeholders = &stakeholders, .interventions = &interventions, .manager_support = 7, .authority = 5 };
}

test "selection pressure rises with interruptions and invisibility" {
    const p = sampleProfile();
    try std.testing.expect(selectionPressure(p) > 0.45);
    try std.testing.expect(selectionPressure(p) < 0.80);
}

test "niche breadth returns normalized score" {
    const p = sampleProfile();
    const b = nicheBreadth(p);
    try std.testing.expect(b >= 0);
    try std.testing.expect(b <= 1);
}

test "single stakeholder risk is ratio" {
    const p = sampleProfile();
    try std.testing.expect(singleStakeholderRisk(p) > 0.30);
    try std.testing.expect(singleStakeholderRisk(p) < 0.60);
}

test "intervention ranking favors safe reversible leverage" {
    const p = sampleProfile();
    const best = bestIntervention(p);
    try std.testing.expect(std.mem.eql(u8, best.name, "visible prevention ledger"));
    try std.testing.expect(std.mem.eql(u8, best.risk, "low"));
}

test "analysis identifies a primary pressure" {
    const p = sampleProfile();
    const a = analyze(p);
    try std.testing.expect(a.pressure_index > 0.0);
    try std.testing.expect(a.top_intervention.score > 0.5);
    try std.testing.expect(a.manager_brief.len > 20);
}

test "pressure improves when visibility and reward improve" {
    const bad = sampleProfile();
    const good_tasks = [_]Task{
        .{ .name = "planned prevention", .energy = 8, .visibility = 8, .interruptions = 2, .reward = 8, .importance = 8 },
        .{ .name = "mentoring", .energy = 9, .visibility = 7, .interruptions = 2, .reward = 7, .importance = 6 },
    };
    const good = RoleProfile{ .title = "better habitat", .tasks = &good_tasks, .stakeholders = bad.stakeholders, .interventions = bad.interventions, .manager_support = 8, .authority = 7 };
    try std.testing.expect(selectionPressure(good) < selectionPressure(bad));
}

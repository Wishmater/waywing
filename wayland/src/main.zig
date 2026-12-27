//! Wayland host for a Flutter application using filo.
//!
//! The host expects this layout next to the executable:
//!
//!   <app_name>
//!   lib/libflutter_engine.so
//!   lib/libapp.so          (release only)
//!   data/icudtl.dat
//!   data/flutter_assets/
//!
//! `FILO_ENGINE_LIB`, `FILO_ICU_DATA`, `FILO_ASSETS` and `FILO_AOT_LIB`
//! override the derived paths. `FILO_DART_ENTRYPOINT_ARGS` adds arguments for
//! Dart's `main(List<String> args)` before the command-line arguments.
//!
//! Extra native code and future plugins belong here: add modules to
//! `build.zig`, import them below, and initialize them before `filo.run`.

const std = @import("std");
const filo = @import("filo");

var runtime: *filo.Runtime = undefined;

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    var arena = std.heap.ArenaAllocator.init(gpa);
    const argv = try init.minimal.args.toSlice(arena.allocator());

    const config = try loadConfig(init, arena.allocator(), argv);
    runtime = try filo.Runtime.init(init.gpa, init.io, config);
    arena.deinit();
    defer runtime.deinit();
    try runtime.run();
}

fn loadConfig(
    init: std.process.Init,
    arena: std.mem.Allocator,
    argv: []const []const u8,
) !filo.Config {
    const env = init.environ_map;
    const root = try std.process.executableDirPathAlloc(init.io, arena);
    const extra_args = if (argv.len > 1) argv[1..] else argv[0..0];
    const dart_args = if (env.get("FILO_DART_ENTRYPOINT_ARGS")) |value|
        try appendArgs(arena, try splitArgs(arena, value), extra_args)
    else
        extra_args;

    return .{
        .engine_lib = env.get("FILO_ENGINE_LIB") orelse
            try join(arena, root, "lib/libflutter_engine.so"),
        .icu_data = env.get("FILO_ICU_DATA") orelse
            try join(arena, root, "data/icudtl.dat"),
        .assets = env.get("FILO_ASSETS") orelse
            try join(arena, root, "data/flutter_assets"),
        .aot_lib = try optionalPath(init.io, arena, env.get("FILO_AOT_LIB"), root, "lib/libapp.so"),
        .force_impeller = env.get("FORCE_IMPELLER") != null,
        .vulkan_validation = env.get("FILO_VULKAN_VALIDATION") != null,
        .trace = env.get("FILO_TRACE") != null,
        .bootstrap_layer = false, // env.get("FILO_LAYER_ONLY") != null,
        .dart_entrypoint_args = dart_args,
    };
}

fn join(arena: std.mem.Allocator, root: []const u8, sub_path: []const u8) ![]const u8 {
    return std.fs.path.join(arena, &.{ root, sub_path });
}

fn optionalPath(
    io: std.Io,
    arena: std.mem.Allocator,
    override: ?[]const u8,
    root: []const u8,
    sub_path: []const u8,
) !?[]const u8 {
    if (override) |path| return path;
    const path = try join(arena, root, sub_path);
    std.Io.Dir.accessAbsolute(io, path, .{}) catch return null;
    return path;
}

fn splitArgs(arena: std.mem.Allocator, value: []const u8) ![]const []const u8 {
    var list: std.ArrayListUnmanaged([]const u8) = .empty;
    var iterator = std.mem.splitScalar(u8, value, '\n');
    while (iterator.next()) |line| {
        if (line.len == 0) continue;
        try list.append(arena, line);
    }
    return try list.toOwnedSlice(arena);
}

fn appendArgs(
    arena: std.mem.Allocator,
    base: []const []const u8,
    extra: []const []const u8,
) ![]const []const u8 {
    if (extra.len == 0) return base;
    const result = try arena.alloc([]const u8, base.len + extra.len);
    @memcpy(result[0..base.len], base);
    @memcpy(result[base.len..], extra);
    return result;
}

pub export fn waywing_create_region() *filo.wl.Region {
    const region = runtime.app.ctx.globals.compositor.?.createRegion() catch unreachable;
    region.add(0, 0, 1 << 30, 1 << 30);
    return region;
}

pub export fn waywing_destroy_region(region: *filo.wl.Region) void {
    region.destroy();
}

pub export fn waywing_region_add(region: *filo.wl.Region, x: i32, y: i32, width: i32, height: i32) void {
    region.add(x, y, width, height);
}

pub export fn waywing_region_subtract(region: *filo.wl.Region, x: i32, y: i32, width: i32, height: i32) void {
    region.subtract(x, y, width, height);
}

pub export fn waywing_set_input_region(view_id: filo.engine.ViewId, region: *filo.wl.Region) void {
    const view = runtime.view_by_id(view_id);
    if (view) |v| {
        v.surface.wl_surface.setInputRegion(region);
    }
}

const Cb = *const fn (token: [*:0]const u8) callconv(.c) void;
pub export fn waywing_get_activation_token(
    view_id: filo.engine.ViewId,
    cb: Cb,
) void {
    const conn = runtime.app.ctx.conn;
    const view = runtime.view_by_id(view_id);
    const token = conn.globals.activation.?.getActivationToken() catch unreachable;
    token.setSerial(conn.last_serial orelse 0, conn.seat.?);
    if (view) |v| {
        token.setSurface(v.win.surface);
    }
    token.setListener(Cb, onTokenEvent, cb);
    token.commit();
}

fn onTokenEvent(token: *filo.xdg.ActivationTokenV1, event: filo.xdg.ActivationTokenV1.Event, cb: Cb) void {
    switch (event) {
        .done => |v| {
            cb(v.token);
            token.destroy();
        },
    }
}

const CaptureCallback = *const fn (
    result: i32,
    failure: i32,
    format: u32,
    width: u32,
    height: u32,
    stride: u32,
    y_invert: u8,
    pixels: ?[*]const u8,
    len: usize,
) callconv(.c) void;

const CaptureContext = struct {
    callback: CaptureCallback,
};

pub export fn waywing_capture_available() u8 {
    return @intFromBool(runtime.captureAvailable());
}

pub export fn waywing_pointer_position(
    view_id: filo.engine.ViewId,
    x: *f64,
    y: *f64,
) u8 {
    const view = runtime.view_by_id(view_id) orelse return 0;
    const input = &runtime.inp;
    const surface = input.pointer_surface orelse return 0;
    if (surface != view.win.surface) return 0;
    x.* = input.mouse_x;
    y.* = input.mouse_y;
    return 1;
}

pub export fn waywing_capture_output(
    output_name: ?[*:0]const u8,
    callback: ?CaptureCallback,
) i32 {
    const cb = callback orelse return -1;
    const context = std.heap.c_allocator.create(CaptureContext) catch return -2;
    context.* = .{ .callback = cb };
    const name: ?[]const u8 = if (output_name) |ptr| std.mem.span(ptr) else null;
    runtime.captureOutput(name, context, onCaptureResult) catch |err| {
        std.debug.print("waywing: capture start failed: {}\n", .{err});
        std.heap.c_allocator.destroy(context);
        return -3;
    };
    return 0;
}

fn onCaptureResult(ctx: ?*anyopaque, result: filo.capture.Result) void {
    const context: *CaptureContext = @ptrCast(@alignCast(ctx.?));
    const callback = context.callback;
    std.heap.c_allocator.destroy(context);
    switch (result) {
        .frame => |frame| callback(
            0,
            0,
            @intCast(@intFromEnum(frame.format)),
            frame.width,
            frame.height,
            frame.stride,
            @intFromBool(frame.y_invert),
            frame.pixels.ptr,
            frame.pixels.len,
        ),
        .failed => |failure| callback(
            1,
            captureFailureCode(failure),
            0,
            0,
            0,
            0,
            0,
            null,
            0,
        ),
    }
}

fn captureFailureCode(failure: filo.capture.Failure) i32 {
    return switch (failure) {
        .failed => 1,
        .no_shm_buffer => 2,
        .invalid_buffer => 3,
        .out_of_memory => 4,
    };
}

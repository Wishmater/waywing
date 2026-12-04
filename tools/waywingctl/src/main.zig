const std = @import("std");
const lib = @import("lib");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const io = init.io;
    const argv = try init.minimal.args.toSlice(arena);
    var arg_index: usize = 1;
    var arg = nextArg(argv, &arg_index, io);

    var socket_path: ?[]const u8 = null;

    if (std.mem.eql(u8, arg, "--help") or std.mem.eql(u8, arg, "-h")) {
        printHelp(io);
    }
    if (std.mem.eql(u8, arg, "--socket") or std.mem.eql(u8, arg, "-s")) {
        arg = nextArg(argv, &arg_index, io);
        socket_path = arg;
        arg = nextArg(argv, &arg_index, io);
    } else if (std.mem.startsWith(u8, arg, "--socket=")) {
        socket_path = arg["--socket=".len..];
        arg = nextArg(argv, &arg_index, io);
    } else if (std.mem.startsWith(u8, arg, "-s=")) {
        socket_path = arg["-s=".len..];
        arg = nextArg(argv, &arg_index, io);
    }

    if (socket_path == null) {
        const runtimeDir = init.environ_map.get("XDG_RUNTIME_DIR") orelse @panic("no XDG_RUNTIME_DIR en var found");
        socket_path = try std.fs.path.join(arena, &.{ runtimeDir, "waywing/waywing.sock" });
    }

    var buffer: [1024]u8 = undefined;
    var client = lib.WaywingClient.connect(io, socket_path.?, &buffer) catch |err| {
        switch (err) {
            error.FileNotFound => {
                printOut(io, "socket not found\n", .{});
                printHelp(io);
            },
            else => {
                printOut(io, "error: {s}\n", .{@errorName(err)});
                printHelp(io);
            },
        }
    };
    defer client.deinit();

    if (std.mem.eql(u8, arg, "list")) {
        const response = try client.list(arena);
        std.debug.assert(response.status == 200);
        printOut(io, "{s}", .{response.body});
        return;
    }

    var stdInBuffer: [1024]u8 = undefined;
    var stdin: ?std.Io.File.Reader = std.Io.File.stdin().readerStreaming(io, &stdInBuffer);
    if (std.Io.File.stdin().isTty(io) catch false) {
        stdin = null;
    }
    const response = try client.sendCmd(arena, arg, if (stdin) |*v| v else null);
    if (response.status >= 400) {
        printOut(io, "bad status code {d}\n", .{response.status});
    }
    printOut(io, "{s}", .{response.body});
    if (response.status >= 400) {
        std.process.exit(1);
    }
}

fn nextArg(argv: []const []const u8, index: *usize, io: std.Io) []const u8 {
    if (index.* >= argv.len) printHelp(io);
    defer index.* += 1;
    return argv[index.*];
}

fn printOut(io: std.Io, comptime fmt: []const u8, args: anytype) void {
    var buff: [50]u8 = undefined;
    var stdoutW = std.Io.File.stdout().writerStreaming(io, &buff);
    stdoutW.interface.print(fmt, args) catch unreachable;
    stdoutW.interface.flush() catch unreachable;
}

fn printHelp(io: std.Io) noreturn {
    const help_text =
        \\Usage: waywing_client [OPTIONS] COMMAND
        \\
        \\Flags:
        \\  -h, --help            Print this help message
        \\  -s, --socket PATH     Specify socket path (default: $XDG_RUNTIME_DIR/waywing/waywing.sock)
        \\
        \\Commands:
        \\  list                  List available actions
        \\  <action-name>         Send an action to the server
        \\
    ;

    printOut(io, help_text, .{});
    std.process.exit(1);
}

const std = @import("std");
const gio = @import("gio");
const gtk = @import("gtk");

const Application = @import("./application.zig").Application;
const Window = @import("./bar/window.zig").Window;

const Error = error{ ResourceNotFound, ResourceLoadFailed };

fn open_dir(cwd: *const std.fs.Dir, resource_dir: []const u8) !std.fs.Dir {
    if (resource_dir.len == 0) return Error.ResourceNotFound;
    if (resource_dir[0] == '/') return std.fs.openDirAbsolute(resource_dir, .{});
    return cwd.openDir(resource_dir, .{});
}

fn register_niri_panel_resources(allocator: std.mem.Allocator) !void {
    const env_map = try allocator.create(std.process.EnvMap);
    env_map.* = try std.process.getEnvMap(allocator);
    defer env_map.deinit();

    const data_dirs = env_map.get("XDG_DATA_DIRS") orelse "/usr/share";
    var data_dirs_iterator = std.mem.splitScalar(u8, data_dirs, ':');
    const cwd = std.fs.cwd();
    var niri_panel_data_dir: ?std.fs.Dir = null;

    while (data_dirs_iterator.next()) |data_dir| {
        const niri_shell_dir = try std.fs.path.join(allocator, &[_][]const u8{ data_dir, "niri-shell" });
        defer allocator.destroy(&niri_shell_dir);

        niri_panel_data_dir = open_dir(&cwd, niri_shell_dir) catch {
            continue;
        };

        break;
    }

    var found_data_dir = niri_panel_data_dir orelse {
        return Error.ResourceNotFound;
    };
    defer found_data_dir.close();

    const panel_file = try found_data_dir.realpathAlloc(allocator, "niri-shell.gresource");
    defer allocator.destroy(&panel_file);
    const panel_file_nullterminated = try allocator.dupeZ(u8, panel_file);
    defer allocator.destroy(&panel_file_nullterminated);

    const resource = gio.Resource.load(panel_file_nullterminated.ptr, null) orelse {
        return Error.ResourceLoadFailed;
    };

    gio.resourcesRegister(resource);
}

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    try register_niri_panel_resources(arena.allocator());

    // const app: *c.AstalApplication = c.astal_application_new();
    // const gtkApp: *gtk.Application = @ptrCast(app);

    // const window = Window.new(gtkApp);

    // gtkApp.addWindow(window.as(gtk.Window));
    // gtk.Window.present(window.as(gtk.Window));
    const status = gio.Application.run(Application.new().as(gio.Application), @intCast(std.os.argv.len), std.os.argv.ptr);
    std.process.exit(@intCast(status));

    // const app: *c.AstalApplication = c.astal_application_new();
    // const gtkApp: *gtk.Application = @ptrCast(app);

    // _ = gio.Application.signals.activate.connect(app.as(gio.Application), ?*anyopaque, &activate, null, .{});

    // const status = gio.Application.run(app.as(gio.Application), @intCast(std.os.argv.len), std.os.argv.ptr);
    // std.process.exit(0);
}

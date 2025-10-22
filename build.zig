const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const gobject = b.dependency("gobject", .{});
    // const pretty = b.dependency("pretty", .{ .target = target, .optimize = optimize });

    const blp = b.addSystemCommand(&.{"blueprint-compiler"});
    blp.addArg("batch-compile");
    const blp_output = blp.addOutputDirectoryArg("src");
    blp.addDirectoryArg(b.path("src"));
    blp.addFileArg(b.path("src/bar/top_bar/window.blp"));
    blp.addFileArg(b.path("src/bar/bottom_bar/window.blp"));
    blp.addFileArg(b.path("src/bar/left_bar/window.blp"));
    blp.addFileArg(b.path("src/bar/right_bar/window.blp"));
    blp.addFileArg(b.path("src/bar/corner/top_left_corner_window.blp"));
    blp.addFileArg(b.path("src/bar/corner/top_right_corner_window.blp"));
    blp.addFileArg(b.path("src/bar/corner/bottom_left_corner_window.blp"));
    blp.addFileArg(b.path("src/bar/corner/bottom_right_corner_window.blp"));

    const scss = b.addSystemCommand(&.{"sass"});
    scss.addFileArg(b.path("src/niri-shell.scss"));
    scss.addFileInput(b.path("src/bar/top_bar/window.scss"));
    scss.addFileInput(b.path("src/bar/bottom_bar/window.scss"));
    scss.addFileInput(b.path("src/bar/left_bar/window.scss"));
    scss.addFileInput(b.path("src/bar/right_bar/window.scss"));
    scss.addFileInput(b.path("src/bar/corner/window.scss"));
    const css_output = scss.addOutputFileArg("src/niri-shell.css");

    _ = scss.captureStdErr();

    const glib_resources = b.addSystemCommand(&.{"glib-compile-resources"});
    glib_resources.addFileArg(b.path("src/niri-shell-gresource.xml"));
    glib_resources.addArg("--sourcedir");
    glib_resources.addDirectoryArg(css_output.dirname());
    glib_resources.addArg("--sourcedir");
    glib_resources.addDirectoryArg(blp_output);
    glib_resources.addArg("--internal");
    glib_resources.addArg("--target");
    const gresource = glib_resources.addOutputFileArg("src/niri-shell.gresource");

    glib_resources.step.dependOn(&blp.step);
    glib_resources.step.dependOn(&scss.step);

    const install_glib_resource = b.addInstallFile(gresource, "share/niri-shell/niri-shell.gresource");

    b.getInstallStep().dependOn(&install_glib_resource.step);

    const exe_mod = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });

    const exe = b.addExecutable(.{
        .name = "niri-shell",
        .use_lld = false,
        .use_llvm = false,
        .root_module = exe_mod,
    });

    exe.linkLibC();
    // exe.linkSystemLibrary("astal-4-4.0");
    // exe.linkSystemLibrary("astal-battery-0.1");
    // exe.linkSystemLibrary("astal-io-0.1");
    // exe.linkSystemLibrary("astal-mpris-0.1");
    // exe.linkSystemLibrary("astal-network-0.1");
    // // exe.linkSystemLibrary("astal-niri-0.1");
    // exe.linkSystemLibrary("astal-tray-0.1");
    // exe.linkSystemLibrary("astal-wireplumber-0.1");
    // exe.linkSystemLibrary("glib-2.0");
    // exe.linkSystemLibrary("gobject-2.0");
    // exe.linkSystemLibrary("gtk4");
    // exe.linkSystemLibrary("libadwaita-1");

    exe.root_module.addImport("cairo", gobject.module("cairo1"));
    exe.root_module.addImport("gdk", gobject.module("gdk4"));
    exe.root_module.addImport("gio", gobject.module("gio2"));
    exe.root_module.addImport("glib", gobject.module("glib2"));
    exe.root_module.addImport("gobject", gobject.module("gobject2"));
    exe.root_module.addImport("gtk", gobject.module("gtk4"));
    exe.root_module.addImport("pangocairo", gobject.module("pangocairo1"));
    exe.root_module.addImport("pango", gobject.module("pango1"));
    exe.root_module.addImport("astal", gobject.module("astal4"));
    exe.root_module.addImport("astalmpris", gobject.module("astalmpris0"));
    exe.root_module.addImport("astalbattery", gobject.module("astalbattery0"));
    exe.root_module.addImport("astalwp", gobject.module("astalwp0"));
    exe.root_module.addImport("astalnetwork", gobject.module("astalnetwork0"));
    // exe.root_module.addImport("pretty", pretty.module("pretty"));

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const run_step = b.step("run", "Run the app");
    run_step.dependOn(&run_cmd.step);

    const exe_unit_tests = b.addTest(.{
        .root_module = exe_mod,
    });

    const run_exe_unit_tests = b.addRunArtifact(exe_unit_tests);

    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_exe_unit_tests.step);
}

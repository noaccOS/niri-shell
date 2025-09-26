const gobject = @import("gobject");
const gtk = @import("gtk");
const astal = @import("astal");
const mpris = @import("astalmpris");
const astalbattery = @import("astalbattery");
const astalwp = @import("astalwp");
const glib = @import("glib");
const std = @import("std");

pub const Window = extern struct {
    parent_instance: Parent,

    pub const Parent = astal.Window;

    pub const Private = struct {
        clock: ?[:0]const u8,
        network_icon: ?[:0]const u8,
        volume_icon: ?[:0]const u8,
        battery_visible: bool,
        battery_icon: ?[:0]const u8,
        bluetooth_visible: bool,
        interval: c_uint,
        // player: mpris.Player,

        var offset: c_int = 0;
    };

    pub const getGObjectType = gobject.ext.defineClass(Window, .{
        .instanceInit = &init,
        .classInit = &Class.init,
        .parent_class = &Class.parent,
        .private = .{ .Type = Private, .offset = &Private.offset },
    });

    pub fn new(app: *gtk.Application) *Window {
        return gobject.ext.newInstance(Window, .{ .application = app, .anchor = astal.WindowAnchor{ .top = true, .left = true, .right = true }, .exclusivity = astal.Exclusivity.exclusive });
    }

    pub fn as(win: *Window, comptime T: type) *T {
        return gobject.ext.as(T, win);
    }

    fn init(win: *Window, _: *Class) callconv(.c) void {
        gtk.Widget.initTemplate(win.as(gtk.Widget));
        const win_anyopaque: *anyopaque = @ptrCast(@alignCast(win));
        const win_gobject = win.as(gobject.Object);
        _ = updateTimer(win_anyopaque);
        const interval = glib.timeoutAdd(1000, &updateTimer, win_anyopaque);
        const new_value = gobject.ext.Value.newFrom(interval);
        win_gobject.setProperty("interval", &new_value);

        const battery = astalbattery.getDefault();
        const battery_gobject = battery.as(gobject.Object);
        _ = battery_gobject.bindProperty("is-present", win_gobject, "battery-visible", gobject.BindingFlags.flags_sync_create);
        _ = battery_gobject.bindProperty("icon-name", win_gobject, "battery-icon", gobject.BindingFlags.flags_sync_create);

        // volume
        const wp = astalwp.getDefault();
        const speaker = wp.getDefaultSpeaker();
        const speaker_gobject = speaker.as(gobject.Object);
        _ = speaker_gobject.bindProperty("volume-icon", win_gobject, "volume-icon", gobject.BindingFlags.flags_sync_create);
    }

    fn dispose(win: *Window) callconv(.c) void {
        gtk.Widget.disposeTemplate(win.as(gtk.Widget), getGObjectType());
        gobject.Object.virtual_methods.dispose.call(Class.parent, win.as(Parent));
    }

    fn private(win: *Window) *Private {
        return gobject.ext.impl_helpers.getPrivate(win, Private, Private.offset);
    }

    fn updateTimer(win: ?*anyopaque) callconv(.c) c_int {
        const win_anyopaque = win orelse {
            return @intFromBool(glib.SOURCE_CONTINUE);
        };

        const window: *Window = @ptrCast(@alignCast(win_anyopaque));

        if (glib.DateTime.newNowLocal()) |now| {
            // defer glib.free(now);

            const new_clock = now.format("%a、%b%d日、%R").?;
            const new_value = gobject.ext.Value.newFrom(new_clock);
            // const old_value = &window.private().clock;
            // defer glib.free(old_value);

            gobject.Object.setProperty(window.as(gobject.Object), "clock", &new_value);
        }

        return @intFromBool(glib.SOURCE_CONTINUE);
    }

    pub const properties = struct {
        pub const clock = struct {
            pub const name = "clock";
            const impl = gobject.ext.defineProperty(name, Window, ?[:0]const u8, .{
                .nick = "Clock",
                .default = null,
                .accessor = gobject.ext.privateFieldAccessor(Window, Private, &Private.offset, "clock"),
            });
        };
        pub const network_icon = struct {
            pub const name = "network-icon";
            const impl = gobject.ext.defineProperty("network-icon", Window, ?[:0]const u8, .{
                .nick = "Network Icon",
                .default = null,
                .accessor = gobject.ext.privateFieldAccessor(Window, Private, &Private.offset, "network_icon"),
            });
        };
        pub const volume_icon = struct {
            pub const name = "volume-icon";
            const impl = gobject.ext.defineProperty(name, Window, ?[:0]const u8, .{
                .nick = "Volume Icon",
                .default = null,
                .accessor = gobject.ext.privateFieldAccessor(Window, Private, &Private.offset, "volume_icon"),
            });
        };
        pub const battery_visible = struct {
            pub const name = "battery-visible";
            const impl = gobject.ext.defineProperty(name, Window, bool, .{
                .nick = "Battery visible?",
                .default = false,
                .accessor = gobject.ext.privateFieldAccessor(Window, Private, &Private.offset, "battery_visible"),
            });
        };
        pub const battery_icon = struct {
            pub const name = "battery-icon";
            const impl = gobject.ext.defineProperty(name, Window, ?[:0]const u8, .{
                .nick = "Battery Icon",
                .default = null,
                .accessor = gobject.ext.privateFieldAccessor(Window, Private, &Private.offset, "battery_icon"),
            });
        };
        pub const bluetooth_visible = struct {
            pub const name = "bluetooth-visible";
            const impl = gobject.ext.defineProperty(name, Window, bool, .{
                .nick = "bluetooth visible?",
                .default = true,
                .accessor = gobject.ext.privateFieldAccessor(Window, Private, &Private.offset, "bluetooth_visible"),
            });
        };
        pub const interval = struct {
            pub const name = "interval";
            const impl = gobject.ext.defineProperty(name, Window, c_uint, .{
                .nick = "interval",
                .default = 0,
                .minimum = std.math.minInt(c_uint),
                .maximum = std.math.maxInt(c_uint),
                .accessor = gobject.ext.privateFieldAccessor(Window, Private, &Private.offset, "interval"),
            });
        };
    };

    // fn handleIncremented(_: *ExampleButton, new_value: c_uint, _: ?*anyopaque) callconv(.c) void {
    //     std.debug.print("New button value: {}\n", .{new_value});
    // }

    // fn private(win: *ExampleApplicationWindow) *Private {
    //     return gobject.ext.impl_helpers.getPrivate(win, Private, Private.offset);
    // }

    pub const Class = extern struct {
        parent_class: Parent.Class,

        var parent: *Parent.Class = undefined;

        pub const Instance = Window;

        pub fn as(class: *Class, comptime T: type) *T {
            return gobject.ext.as(T, class);
        }

        fn init(class: *Class) callconv(.c) void {
            gobject.Object.virtual_methods.dispose.implement(class, &dispose);
            class.as(gtk.WidgetClass).setTemplateFromResource("/org/noaccos/NiriShell/bar/window.ui");
            gobject.ext.registerProperties(class, &.{
                properties.clock.impl,
                properties.network_icon.impl,
                properties.volume_icon.impl,
                properties.battery_visible.impl,
                properties.battery_icon.impl,
                properties.bluetooth_visible.impl,
                properties.interval.impl,
            });

            // class.bindTemplateChildPrivate("button", .{});
        }

        // fn bindTemplateChildPrivate(class: *Class, comptime name: [:0]const u8, comptime options: gtk.ext.BindTemplateChildOptions) void {
        //     gtk.ext.impl_helpers.bindTemplateChildPrivate(class, name, Private, Private.offset, options);
        // }
    };
};

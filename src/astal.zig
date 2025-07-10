const gobject = @import("gobject");
const gtk = @import("gtk");

const std = @import("std");
const expect = std.testing.expect;

const c = @cImport({
    @cInclude("astal-4.h");
});

pub const Anchor = packed struct {
    none: bool = false,
    top: bool = false,
    right: bool = false,
    left: bool = false,
    bottom: bool = false,
};

pub const Exclusivity = enum(c_int) {
    Normal = c.ASTAL_EXCLUSIVITY_NORMAL,
    Exclusive = c.ASTAL_EXCLUSIVITY_EXCLUSIVE,
    Ignore = c.ASTAL_EXCLUSIVITY_IGNORE,
};

pub const Layer = enum(c_int) {
    Background = c.ASTAL_LAYER_BACKGROUND,
    Bottom = c.ASTAL_LAYER_BOTTOM,
    Top = c.ASTAL_LAYER_TOP,
    Overlay = c.ASTAL_LAYER_OVERLAY,
};

pub const Keymode = enum(c_int) {
    None = c.ASTAL_KEYMODE_NONE,
    Exclusive = c.ASTAL_KEYMODE_EXCLUSIVE,
    OnDemand = c.ASTAL_KEYMODE_ON_DEMAND,
};

pub const WindowOpts = struct {
    anchor: ?Anchor = null,
    exclusivity: ?Exclusivity = null,
    layer: ?Layer = null,
    keymode: ?Keymode = null,
    namespace: ?[]const u8 = null,
};

pub const Window = extern struct {
    parent_instance: Parent,

    pub const Parent = gtk.Window;

    const Private = c.AstalWindowPrivate;

    pub fn getGObjectType() gobject.Type {
        return @intCast(c.astal_window_get_type());
    }

    pub fn as(window: *Window, comptime T: type) *T {
        return gobject.ext.as(T, window);
    }

    pub fn new(opts: WindowOpts) *Window {
        const astal_window = c.astal_window_new();
        if (opts.exclusivity) |exclusivity| set_exclusivity(astal_window, exclusivity);
        if (opts.keymode) |keymode| set_key_mode(astal_window, keymode);
        if (opts.layer) |layer| set_layer(astal_window, layer);
        if (opts.anchor) |anchor| set_anchor(astal_window, anchor);
        if (opts.namespace) |namespace| set_namespace(astal_window, namespace);
        return gobject.ext.as(Window, astal_window);
    }

    pub fn setNamespace(window: *Window, namespace: []const u8) void {
        const astal_window = window.as(c.AstalWindow);
        set_namespace(astal_window, namespace);
    }

    fn set_namespace(window: *c.AstalWindow, namespace: []const u8) void {
        c.astal_window_set_namespace(window, namespace);
    }

    pub fn setAnchor(window: *Window, anchor: *Anchor) void {
        const astal_window = window.as(c.AstalWindow);
        set_anchor(astal_window, anchor);
    }

    fn set_anchor(window: *c.AstalWindow, anchor: *Anchor) void {
        c.astal_window_set_anchor(window, anchor_to_astal_anchor(anchor));
    }

    pub fn setExclusivity(window: *Window, exclusivity: *Exclusivity) void {
        const astal_window = window.as(c.AstalWindow);
        set_exclusivity(astal_window, exclusivity);
    }

    fn set_exclusivity(window: *c.AstalWindow, exclusivity: *Exclusivity) void {
        c.astal_window_set_exclusivity(window, @intFromEnum(exclusivity));
    }

    pub fn setLayer(window: *Window, layer: *Layer) void {
        const astal_window = window.as(c.AstalWindow);
        set_layer(astal_window, layer);
    }

    fn set_layer(window: *c.AstalWindow, layer: *Layer) void {
        c.astal_window_set_layer(window, @intFromEnum(layer));
    }

    pub fn setKeyMode(window: *Window, keymode: *Keymode) void {
        const astal_window = window.as(c.AstalWindow);
        set_key_mode(astal_window, keymode);
    }

    fn set_key_mode(window: *c.AstalWindow, keymode: *Keymode) void {
        c.astal_window_set_keymode(window, @intFromEnum(keymode));
    }

    fn init(win: *Window, _: *Class) callconv(.c) void {
        gtk.Widget.initTemplate(win.as(gtk.Widget));
    }

    fn dispose(win: *Window) callconv(.c) void {
        gobject.Object.virtual_methods.dispose.call(Class.parent, win.as(Parent));
    }

    pub const Class = extern struct {
        parent_class: Parent.Class,

        var parent: *Parent.Class = undefined;

        pub const Instance = Window;

        pub fn as(class: *Class, comptime T: type) *T {
            return gobject.ext.as(T, class);
        }
    };
};

fn anchor_to_astal_anchor(anchor: *const Anchor) c_int {
    const value_u5: u5 = @bitCast(anchor.*);
    const value: c_int = @intCast(value_u5);
    return value;
}

test "anchor" {
    const none = Anchor{ .none = true };
    const top = Anchor{ .top = true };
    const bottom = Anchor{ .bottom = true };
    const left = Anchor{ .left = true };
    const right = Anchor{ .right = true };

    const default_anchor = Anchor{ .top = true, .left = true, .right = true };
    const default_astal_anchor = c.ASTAL_WINDOW_ANCHOR_TOP | c.ASTAL_WINDOW_ANCHOR_LEFT | c.ASTAL_WINDOW_ANCHOR_RIGHT;

    try expect(anchor_to_astal_anchor(&none) == c.ASTAL_WINDOW_ANCHOR_NONE);
    try expect(anchor_to_astal_anchor(&top) == c.ASTAL_WINDOW_ANCHOR_TOP);
    try expect(anchor_to_astal_anchor(&right) == c.ASTAL_WINDOW_ANCHOR_RIGHT);
    try expect(anchor_to_astal_anchor(&left) == c.ASTAL_WINDOW_ANCHOR_LEFT);
    try expect(anchor_to_astal_anchor(&bottom) == c.ASTAL_WINDOW_ANCHOR_BOTTOM);
    try expect(anchor_to_astal_anchor(&default_anchor) == default_astal_anchor);
}

pub const Application = extern struct {
    parent_instance: gtk.Application,
    priv: ?*c.AstalApplicationPrivate,

    pub const Parent = gtk.Application;

    pub fn getGObjectType() gobject.Type {
        return @intCast(c.astal_application_get_type());
    }

    pub fn new() *Application {
        const astal_application = c.astal_application_new();
        return @ptrCast(@alignCast(astal_application));
    }

    pub fn as(app: *Application, comptime T: type) *T {
        return @ptrCast(@alignCast(app));
    }

    pub const Class = extern struct {
        parent_class: Parent.Class,

        pub const Instance = Application;

        pub fn as(class: *Class, comptime T: type) *T {
            return gobject.ext.as(T, class);
        }
    };
};
// pub const ApplicationClass = c.AstalApplicationClass;

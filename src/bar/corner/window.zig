const gobject = @import("gobject");
const gtk = @import("gtk");
const astal = @import("astal");
const glib = @import("glib");
const std = @import("std");

pub const Anchor = enum {
    top_left,
    top_right,
    bottom_left,
    bottom_right,
};

pub fn Corner(anchor: Anchor) type {
    return extern struct {
        parent_instance: Parent,

        pub const Window = @This();
        pub const Parent = astal.Window;

        pub const Private = struct {
            var offset: c_int = 0;
        };

        pub fn getGObjectType() gobject.Type {
            const name = switch (anchor) {
                .top_left => "top_left_window_corner",
                .top_right => "top_right_window_corner",
                .bottom_left => "bottom_left_window_corner",
                .bottom_right => "bottom_right_window_corner",
            };

            return gobject.ext.defineClass(Window, .{
                .instanceInit = &init,
                .name = name,
                .classInit = &Class.init,
                .parent_class = &Class.parent,
            })();
        }

        pub fn new(app: *gtk.Application) *Window {
            const window_anchor: astal.WindowAnchor = switch (anchor) {
                .top_left => .{ .top = true, .left = true },
                .top_right => .{ .top = true, .right = true },
                .bottom_left => .{ .bottom = true, .left = true },
                .bottom_right => .{ .bottom = true, .right = true },
            };
            return gobject.ext.newInstance(Window, .{
                .application = app,
                .anchor = window_anchor,
                .exclusivity = astal.Exclusivity.normal,
                .layer = astal.Layer.overlay,
            });
        }

        pub fn as(win: *Window, comptime T: type) *T {
            return gobject.ext.as(T, win);
        }
        fn init(win: *Window, _: *Class) callconv(.c) void {
            const corner_class = switch (anchor) {
                .top_left => "top-left-corner",
                .top_right => "top-right-corner",
                .bottom_left => "bottom-left-corner",
                .bottom_right => "bottom-right-corner",
            };

            const win_gtk = win.as(gtk.Window);
            win_gtk.setDefaultSize(12, 12);

            const win_widget = win.as(gtk.Widget);
            win_widget.addCssClass("bar-window");
            win_widget.addCssClass("corner");
            win_widget.addCssClass(corner_class);
            win_widget.initTemplate();
        }

        fn dispose(win: *Window) callconv(.c) void {
            gtk.Widget.disposeTemplate(win.as(gtk.Widget), getGObjectType());
            gobject.Object.virtual_methods.dispose.call(Class.parent, win.as(Parent));
        }

        fn private(win: *Window) *Private {
            return gobject.ext.impl_helpers.getPrivate(win, Private, Private.offset);
        }

        pub const properties = {};

        pub const Class = extern struct {
            parent_class: Parent.Class,

            var parent: *Parent.Class = undefined;

            pub const Instance = Window;

            pub fn as(class: *Class, comptime T: type) *T {
                return gobject.ext.as(T, class);
            }

            fn init(class: *Class) callconv(.c) void {
                const resource_template = switch (anchor) {
                    .top_left => "/org/noaccos/NiriShell/bar/corner/top_left_corner_window.ui",
                    .top_right => "/org/noaccos/NiriShell/bar/corner/top_right_corner_window.ui",
                    .bottom_left => "/org/noaccos/NiriShell/bar/corner/bottom_left_corner_window.ui",
                    .bottom_right => "/org/noaccos/NiriShell/bar/corner/bottom_right_corner_window.ui",
                };
                gobject.Object.virtual_methods.dispose.implement(class, &dispose);
                class.as(gtk.WidgetClass).setTemplateFromResource(resource_template);
                gobject.ext.registerProperties(class, &.{});
            }
        };
    };
}

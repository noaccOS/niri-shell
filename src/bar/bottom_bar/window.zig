const gobject = @import("gobject");
const gtk = @import("gtk");
const astal = @import("astal");
const mpris = @import("astalmpris");
const glib = @import("glib");
const std = @import("std");

pub const Window = BottomWindow;

pub const BottomWindow = extern struct {
    parent_instance: Parent,

    pub const Parent = astal.Window;

    pub const Private = struct {
        var offset: c_int = 0;
    };

    pub const getGObjectType = gobject.ext.defineClass(Window, .{
        .instanceInit = &init,
        .classInit = &Class.init,
        .parent_class = &Class.parent,
    });

    pub fn new(app: *gtk.Application) *Window {
        return gobject.ext.newInstance(Window, .{ .application = app, .anchor = astal.WindowAnchor{ .bottom = true, .left = true, .right = true }, .exclusivity = astal.Exclusivity.exclusive });
    }

    pub fn as(win: *Window, comptime T: type) *T {
        return gobject.ext.as(T, win);
    }

    fn init(win: *Window, _: *Class) callconv(.c) void {
        win.as(gtk.Window).setDefaultSize(12, 12);
        const win_widget = win.as(gtk.Widget);
        win_widget.addCssClass("bar-window");
        win_widget.addCssClass("bottom");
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
            gobject.Object.virtual_methods.dispose.implement(class, &dispose);
            class.as(gtk.WidgetClass).setTemplateFromResource("/org/noaccos/NiriShell/bar/bottom_bar/window.ui");
            gobject.ext.registerProperties(class, &.{});
        }
    };
};

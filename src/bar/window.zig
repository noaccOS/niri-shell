const gobject = @import("gobject");
const gtk = @import("gtk");
const astal = @import("astal4");

pub const Window = extern struct {
    parent_instance: Parent,

    pub const Parent = astal.Window;

    // const Private = struct {
    //     var offset: c_int = 0;
    // };

    pub const getGObjectType = gobject.ext.defineClass(Window, .{
        .instanceInit = &init,
        .classInit = &Class.init,
        .parent_class = &Class.parent,
        // .private = .{ .Type = Private, .offset = &Private.offset },
    });

    pub fn new(app: *gtk.Application) *Window {
        return gobject.ext.newInstance(Window, .{
            .application = app,
        });
    }

    pub fn as(win: *Window, comptime T: type) *T {
        return gobject.ext.as(T, win);
    }

    fn init(win: *Window, _: *Class) callconv(.c) void {
        gtk.Widget.initTemplate(win.as(gtk.Widget));
    }

    fn dispose(win: *Window) callconv(.c) void {
        gtk.Widget.disposeTemplate(win.as(gtk.Widget), getGObjectType());
        gobject.Object.virtual_methods.dispose.call(Class.parent, win.as(Parent));
    }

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
            // class.bindTemplateChildPrivate("button", .{});
        }

        // fn bindTemplateChildPrivate(class: *Class, comptime name: [:0]const u8, comptime options: gtk.ext.BindTemplateChildOptions) void {
        //     gtk.ext.impl_helpers.bindTemplateChildPrivate(class, name, Private, Private.offset, options);
        // }
    };
};

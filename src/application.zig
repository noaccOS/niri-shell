const Bar = @import("./bar/window.zig").Window;
const astal = @import("astal");
const gio = @import("gio");
const gobject = @import("gobject");
const gtk = @import("gtk");

pub const Application = extern struct {
    parent_instance: Parent,

    pub const Parent = astal.Application;

    pub const getGObjectType = gobject.ext.defineClass(Application, .{
        .classInit = &Class.init,
    });

    pub fn new() *Application {
        return gobject.ext.newInstance(Application, .{
            .application_id = "org.noaccos.NiriShell",
            .flags = gio.ApplicationFlags{ .handles_open = true },
        });
    }

    pub fn as(app: *Application, comptime T: type) *T {
        return gobject.ext.as(T, app);
    }

    fn activateImpl(app: *Application) callconv(.c) void {
        const win = Bar.new(app.as(gtk.Application));

        gtk.Window.present(win.as(gtk.Window));
    }

    pub const Class = extern struct {
        parent_class: Parent.Class,

        pub const Instance = Application;

        pub fn as(class: *Class, comptime T: type) *T {
            return gobject.ext.as(T, class);
        }

        fn init(class: *Class) callconv(.c) void {
            gio.Application.virtual_methods.activate.implement(class, &activateImpl);
        }
    };
};

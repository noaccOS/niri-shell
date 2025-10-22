const astal = @import("astal");
const bar = @import("./bar/bar.zig");
const gio = @import("gio");
const glib = @import("glib");
const gobject = @import("gobject");
const gdk = @import("gdk");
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
        const gtk_app = app.as(gtk.Application);
        if (gdk.Display.getDefault()) |display| {
            const provider = gtk.CssProvider.new();
            provider.loadFromResource("/org/noaccos/NiriShell/niri-shell.css");
            gtk.StyleContext.addProviderForDisplay(display, provider.as(gtk.StyleProvider), gtk.STYLE_PROVIDER_PRIORITY_USER);
        }

        bar.show(gtk_app);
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

const top_bar = @import("./top_bar/window.zig");
const bottom_bar = @import("./bottom_bar/window.zig");
const left_bar = @import("./left_bar/window.zig");
const right_bar = @import("./right_bar/window.zig");
const corner = @import("./corner/window.zig");
const gtk = @import("gtk");

pub fn show(app: *gtk.Application) void {
    const top = top_bar.Window.new(app).as(gtk.Window);
    const bottom = bottom_bar.Window.new(app).as(gtk.Window);
    const left = left_bar.Window.new(app).as(gtk.Window);
    const right = right_bar.Window.new(app).as(gtk.Window);

    const top_left_corner = corner.Corner(.top_left).new(app).as(gtk.Window);
    const top_right_corner = corner.Corner(.top_right).new(app).as(gtk.Window);
    const bottom_left_corner = corner.Corner(.bottom_left).new(app).as(gtk.Window);
    const bottom_right_corner = corner.Corner(.bottom_right).new(app).as(gtk.Window);

    inline for ([_]*gtk.Window{ top, bottom, left, right, top_left_corner, top_right_corner, bottom_left_corner, bottom_right_corner }) |bar| {
        gtk.Window.present(bar.as(gtk.Window));
    }
}

const astalwp = @import("astalwp");
const gobject = @import("gobject");
const glib = @import("glib");

pub fn init(window: *gobject.Object, interval_property: [:0]const u8) void {
    const window_anyopaque: *anyopaque = @ptrCast(@alignCast(window));
    _ = updateTimer(window_anyopaque);
    const interval = glib.timeoutAdd(1000, &updateTimer, window_anyopaque);
    const new_value = gobject.ext.Value.newFrom(interval);
    window.setProperty(interval_property, &new_value);
}

fn updateTimer(win: ?*anyopaque) callconv(.c) c_int {
    const win_anyopaque = win orelse {
        return @intFromBool(glib.SOURCE_CONTINUE);
    };

    const window: *gobject.Object = @ptrCast(@alignCast(win_anyopaque));

    if (glib.DateTime.newNowLocal()) |now| {
        // defer glib.free(now);

        const new_clock = now.format("%a、%b%d日、%R").?;
        const new_value = gobject.ext.Value.newFrom(new_clock);
        // const old_value = &window.private().clock;
        // defer glib.free(old_value);

        window.setProperty("clock", &new_value);
    }

    return @intFromBool(glib.SOURCE_CONTINUE);
}

const astalnetwork = @import("astalnetwork");
const gobject = @import("gobject");

var networkBinding: ?*gobject.Binding = null;
var iconProperty: [:0]const u8 = undefined;

pub fn init(window: *gobject.Object, visible_property: [:0]const u8, icon_property: [:0]const u8) ?*gobject.Binding {
    if (networkBinding != null) {
        return null;
    }
    iconProperty = icon_property;
    const network = astalnetwork.getDefault();
    const syncNetworkFunction: ?*const fn (*gobject.Binding, *const gobject.Value, *gobject.Value, ?*anyopaque) callconv(.c) c_int = &syncNetwork;
    return network.as(gobject.Object).bindPropertyFull("primary", window, visible_property, gobject.BindingFlags.flags_sync_create, syncNetworkFunction, null, @ptrCast(@alignCast(window)), null);
}

pub fn syncNetwork(_: *gobject.Binding, network_state: *const gobject.Value, visible: *gobject.Value, window: ?*anyopaque) callconv(.c) c_int {
    if (networkBinding) |binding| {
        binding.unbind();
    }
    const window_opaque = window orelse return @intFromBool(false);
    const win_gobject: *gobject.Object = @ptrCast(@alignCast(window_opaque));
    const network_state_enum: astalnetwork.Primary = @enumFromInt(network_state.getEnum());
    switch (network_state_enum) {
        astalnetwork.Primary.wifi => if (astalnetwork.getDefault().getWifi()) |wifi| {
            networkBinding = wifi.as(gobject.Object).bindProperty("icon_name", win_gobject, iconProperty, gobject.BindingFlags.flags_sync_create);
            visible.setBoolean(@intFromBool(true));
        },
        astalnetwork.Primary.wired => if (astalnetwork.getDefault().getWired()) |wired| {
            networkBinding = wired.as(gobject.Object).bindProperty("icon-name", win_gobject, iconProperty, gobject.BindingFlags.flags_sync_create);
            visible.setBoolean(@intFromBool(true));
        },
        else => {
            networkBinding = null;
            visible.setBoolean(@intFromBool(false));
        },
    }

    return @intFromBool(true);
}

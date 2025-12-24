const astalnetwork = @import("astalnetwork");
const gobject = @import("gobject");

var networkBinding: ?*gobject.Binding = null;
var iconProperty: [:0]const u8 = undefined;

pub fn init(window: *gobject.Object, visible_property: [:0]const u8, icon_property: [:0]const u8) ?*gobject.Binding {
    if (networkBinding != null) {
        return null;
    }
    iconProperty = icon_property;
    const primary_network_sync 
    const network = astalnetwork.getDefault();
    if (network.getWifi()) |wifi| {
    const wifi_gobject = wifi.as(gobject.Object);
    wifi_gobject.bindProperty("icon_name", win_gobject, wifi_icon, gobject.BindingFlags.flags_sync_create);

    const wifi_visible_sync = &sync

    wifi_gobject.bindProperty

        wifi_gobject.bindPropertyFull(
        "primary",
        win_gobject,
        wifi_visible,
        gobject.BindingFlags.flags_sync_create,
        p_transform_to: ?*const fn (*Binding, *const Value, *Value, ?*anyopaque) c_int, p_transform_from: ?*const fn (*Binding, *const Value, *Value, ?*anyopaque) c_int, p_user_data: ?*anyopaque, p_notify: ?*const fn (?*anyopaque) void)
    }
    const wired = network.getWired();
    const network_gobject = network.as(gobject.Object);
    const syncNetworkFunction: ?*const fn (*gobject.Binding, *const gobject.Value, *gobject.Value, ?*anyopaque) callconv(.c) c_int = &syncNetwork;
    return network.as(gobject.Object).bindPropertyFull("primary", window, visible_property, gobject.BindingFlags.flags_sync_create, syncNetworkFunction, null, @ptrCast(@alignCast(window)), null);
}

pub fn primaryNetworkSync(_: *gobject.Binding, network_state: *const gobject.Value, _: *const gobject.Value, expected_type: ?*anyopaque) callconv(.c) c_int {
    const type = window orelse return @intFromBool(false);
    const win_gobject: *astalnetwork.Primary = @ptrCast(@alignCast(window_opaque));
}

pub fn syncNetwork(_: *gobject.Binding, network_state: *const gobject.Value, get_defaultvisible: *gobject.Value, window: ?*anyopaque) callconv(.c) c_int {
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

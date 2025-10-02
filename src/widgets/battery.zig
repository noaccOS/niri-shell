const battery = @import("astalbattery");
const gobject = @import("gobject");

pub const InitResult = struct {
    present_binding: *gobject.Binding,
    icon_binding: *gobject.Binding,
};

pub fn init(window: *gobject.Object, present_property: [:0]const u8, icon_property: [:0]const u8) InitResult {
    const device = battery.getDefault();
    const battery_gobject = device.as(gobject.Object);
    const present_binding = battery_gobject.bindProperty("is-present", window, present_property, gobject.BindingFlags.flags_sync_create);
    const icon_binding = battery_gobject.bindProperty("icon-name", window, icon_property, gobject.BindingFlags.flags_sync_create);
    return .{ .present_binding = present_binding, .icon_binding = icon_binding };
}

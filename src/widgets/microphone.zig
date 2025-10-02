const astalwp = @import("astalwp");
const gobject = @import("gobject");

pub const InitResult = struct {
    visible_binding: *gobject.Binding,
    icon_binding: *gobject.Binding,
};

pub fn init(window: *gobject.Object, visible_property: [:0]const u8, icon_property: [:0]const u8) InitResult {
    const wp = astalwp.getDefault();
    const mic = wp.getDefaultMicrophone();
    const mic_gobjct = mic.as(gobject.Object);
    const syncMicStateFunction: ?*const fn (*gobject.Binding, *const gobject.Value, *gobject.Value, ?*anyopaque) callconv(.c) c_int = &syncMicState;

    const visible_binding = mic_gobjct.bindPropertyFull("state", window, visible_property, gobject.BindingFlags.flags_sync_create, syncMicStateFunction, null, null, null);
    const icon_binding = mic_gobjct.bindProperty("volume-icon", window, icon_property, gobject.BindingFlags.flags_sync_create);
    return .{ .visible_binding = visible_binding, .icon_binding = icon_binding };
}

pub fn syncMicState(_: *gobject.Binding, mic_state: *const gobject.Value, visible_property: *gobject.Value, _: ?*anyopaque) callconv(.c) c_int {
    const visible = mic_state.getEnum() == @intFromEnum(astalwp.NodeState.running);
    visible_property.setBoolean(@intFromBool(visible));
    return @intFromBool(true);
}

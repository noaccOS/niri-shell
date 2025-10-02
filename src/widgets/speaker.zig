const astalwp = @import("astalwp");
const gobject = @import("gobject");

pub fn init(window: *gobject.Object, icon_property: [:0]const u8) *gobject.Binding {
    const wp = astalwp.getDefault();
    const speaker = wp.getDefaultSpeaker();
    return speaker.as(gobject.Object).bindProperty("volume-icon", window, icon_property, gobject.BindingFlags.flags_sync_create);
}

// Ithvael: hide Enhanced Celestials' "Enhanced Celestials 2 is now available" popup.
// The mod has no option for it and opens it every time you join a world.
// Client-side. We stay on Enhanced Celestials 1 because Destructive Moon integrates with it.

const $EC2AnnouncementTrigger = Java.loadClass('dev.corgitaco.enhancedcelestials.client.EC2AnnouncementTrigger')
const $Minecraft = Java.loadClass('net.minecraft.client.Minecraft')
const EC2_SCREEN_CLASS = 'dev.corgitaco.enhancedcelestials.client.gui.EC2AnnouncementScreen'

ClientEvents.tick(event => {
  // Clears the "show on next tick" flag that is set on login
  $EC2AnnouncementTrigger.onDisconnect()

  // If it still got opened this tick, close it
  const mc = $Minecraft.getInstance()
  const screen = mc.screen
  if (screen != null && screen.getClass().getName() === EC2_SCREEN_CLASS) {
    mc.setScreen(null)
  }
})
